using AutoMapper;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public sealed class StaffAdministrationService
{
    private readonly AppDbContext _db;
    private readonly IUserRepository _userRepository;
    private readonly IMapper _mapper;

    public StaffAdministrationService(AppDbContext db, IUserRepository userRepository, IMapper mapper)
    {
        _db = db;
        _userRepository = userRepository;
        _mapper = mapper;
    }

    public async Task<StaffProfileDto> CreateStaffAsync(
        CreateStaffRequest request,
        CancellationToken cancellationToken = default)
    {
        var role = ParseStaffRole(request.Role);
        var employeeCode = request.EmployeeCode.Trim().ToUpperInvariant();
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        if (await _db.StaffMembers.AnyAsync(
                staff => staff.EmployeeCode == employeeCode,
                cancellationToken))
        {
            throw new TravelException(409, "EmployeeCodeInUse", "This employee code is already assigned.");
        }

        var station = await _db.Stations.SingleOrDefaultAsync(
            item => item.Id == request.HomeStationId && item.IsActive,
            cancellationToken);
        if (station == null)
            throw new TravelException(404, "StationNotFound", "The active home station was not found.");

        TicketWindow? window = null;
        if (role == StaffRole.Cashier)
        {
            if (request.TicketWindowId is not Guid windowId)
                throw new TravelException(400, "TicketWindowRequired", "Cashiers must be assigned to an active ticket window.");

            window = await _db.TicketWindows.SingleOrDefaultAsync(
                item => item.Id == windowId && item.StationId == station.Id && item.IsActive,
                cancellationToken);
            if (window == null)
                throw new TravelException(400, "InvalidTicketWindow", "The ticket window must be active and belong to the home station.");
        }
        else if (request.TicketWindowId.HasValue)
        {
            throw new TravelException(400, "ConductorCannotHaveWindow", "A conductor cannot be assigned to a cashier ticket window.");
        }

        if (await _userRepository.GetByEmailAsync(request.Email.Trim()) != null ||
            await _userRepository.GetByUserNameAsync(request.UserName.Trim()) != null ||
            await _userRepository.GetByPhoneNumberAsync(request.PhoneNumber.Trim()) != null)
        {
            throw new TravelException(409, "StaffAccountAlreadyExists", "The email, username, or phone number is already in use.");
        }

        var user = new User
        {
            Email = request.Email.Trim(),
            UserName = request.UserName.Trim(),
            FullName = request.FullName.Trim(),
            PhoneNumber = request.PhoneNumber.Trim(),
            EmailConfirmed = true,
            IsActive = true
        };

        var createdUser = await _userRepository.CreateAsync(user, request.Password);
        if (createdUser == null)
            throw new TravelException(400, "StaffAccountCreationFailed", "The staff account could not be created. Check the password and account details.");

        if (!await _userRepository.AddToRoleAsync(createdUser, role.ToString()))
            throw new TravelException(400, "StaffRoleAssignmentFailed", "The staff role could not be assigned.");

        var staff = new Staff
        {
            UserId = createdUser.Id,
            EmployeeCode = employeeCode,
            Role = role,
            HomeStationId = station.Id,
            TicketWindowId = window?.Id,
            IsActive = true
        };
        await _db.StaffMembers.AddAsync(staff, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        staff.User = createdUser;
        staff.HomeStation = station;
        staff.TicketWindow = window;
        return _mapper.Map<StaffProfileDto>(staff);
    }

    public async Task<StaffProfileDto> GetStaffAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        var staff = await _db.StaffMembers.AsNoTracking()
            .Include(item => item.User)
            .Include(item => item.HomeStation)
            .Include(item => item.TicketWindow)
            .SingleOrDefaultAsync(item => item.UserId == userId, cancellationToken);
        if (staff == null)
            throw new TravelException(404, "StaffNotFound", "Staff profile not found.");
        return _mapper.Map<StaffProfileDto>(staff);
    }

    public async Task<IReadOnlyList<StaffProfileDto>> GetStaffByRoleAsync(
        StaffRole role,
        CancellationToken cancellationToken = default)
    {
        if (role is not (StaffRole.Cashier or StaffRole.Conductor))
            throw new TravelException(400, "InvalidStaffRole", "Staff role must be Cashier or Conductor.");

        var staff = await _db.StaffMembers.AsNoTracking()
            .Include(item => item.User)
            .Include(item => item.HomeStation)
            .Include(item => item.TicketWindow)
            .Where(item => item.Role == role)
            .OrderBy(item => item.EmployeeCode)
            .ToListAsync(cancellationToken);
        return _mapper.Map<IReadOnlyList<StaffProfileDto>>(staff);
    }

    public async Task<StaffProfileDto> UpdateStaffAsync(
        Guid userId,
        UpdateStaffRequest request,
        CancellationToken cancellationToken = default)
    {
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        var staff = await _db.StaffMembers
            .Include(item => item.User)
            .Include(item => item.HomeStation)
            .Include(item => item.TicketWindow)
            .SingleOrDefaultAsync(item => item.UserId == userId, cancellationToken);
        if (staff == null)
            throw new TravelException(404, "StaffNotFound", "Staff profile not found.");

        var employeeCode = request.EmployeeCode.Trim().ToUpperInvariant();
        if (await _db.StaffMembers.AnyAsync(
                item => item.UserId != userId && item.EmployeeCode == employeeCode,
                cancellationToken))
        {
            throw new TravelException(409, "EmployeeCodeInUse", "This employee code is already assigned.");
        }

        var station = await _db.Stations.SingleOrDefaultAsync(
            item => item.Id == request.HomeStationId && item.IsActive,
            cancellationToken);
        if (station == null)
            throw new TravelException(404, "StationNotFound", "The active home station was not found.");

        TicketWindow? window = null;
        if (staff.Role == StaffRole.Cashier)
        {
            if (request.TicketWindowId is not Guid windowId)
                throw new TravelException(400, "TicketWindowRequired", "Cashiers must be assigned to an active ticket window.");

            window = await _db.TicketWindows.SingleOrDefaultAsync(
                item => item.Id == windowId && item.StationId == station.Id && item.IsActive,
                cancellationToken);
            if (window == null)
                throw new TravelException(400, "InvalidTicketWindow", "The ticket window must be active and belong to the home station.");
        }
        else if (request.TicketWindowId.HasValue)
        {
            throw new TravelException(400, "ConductorCannotHaveWindow", "A conductor cannot be assigned to a cashier ticket window.");
        }

        var email = request.Email.Trim();
        var userName = request.UserName.Trim();
        var phoneNumber = request.PhoneNumber.Trim();
        var existingEmail = await _userRepository.GetByEmailAsync(email);
        if (existingEmail != null && existingEmail.Id != userId)
            throw new TravelException(409, "EmailAlreadyInUse", "This email address is already in use.");

        var existingUserName = await _userRepository.GetByUserNameAsync(userName);
        if (existingUserName != null && existingUserName.Id != userId)
            throw new TravelException(409, "UserNameAlreadyInUse", "This username is already in use.");

        var existingPhone = await _userRepository.GetByPhoneNumberAsync(phoneNumber);
        if (existingPhone != null && existingPhone.Id != userId)
            throw new TravelException(409, "PhoneAlreadyInUse", "This phone number is already in use.");

        var roles = await _userRepository.GetRolesAsync(staff.User);
        if (!roles.Contains(staff.Role.ToString(), StringComparer.Ordinal))
            throw new TravelException(409, "StaffRoleMismatch", "The staff profile does not match its Identity role.");

        staff.EmployeeCode = employeeCode;
        staff.HomeStationId = station.Id;
        staff.HomeStation = station;
        staff.TicketWindowId = window?.Id;
        staff.TicketWindow = window;
        staff.IsActive = request.IsActive;
        staff.User.Email = email;
        staff.User.UserName = userName;
        staff.User.PhoneNumber = phoneNumber;
        staff.User.FullName = request.FullName.Trim();
        staff.User.IsActive = request.IsActive;

        if (await _userRepository.UpdateAsync(staff.User) == null)
            throw new TravelException(400, "StaffUpdateFailed", "The staff account could not be updated.");

        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return _mapper.Map<StaffProfileDto>(staff);
    }

    public async Task DeactivateStaffAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        var staff = await _db.StaffMembers
            .Include(item => item.User)
            .SingleOrDefaultAsync(item => item.UserId == userId, cancellationToken);
        if (staff == null)
            throw new TravelException(404, "StaffNotFound", "Staff profile not found.");

        staff.IsActive = false;
        staff.User.IsActive = false;
        if (await _userRepository.UpdateAsync(staff.User) == null)
            throw new TravelException(400, "StaffDeactivationFailed", "The staff account could not be deactivated.");

        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<ConductorAssignmentDto>> CreateConductorAssignmentsForAllCarriagesAsync(
        CreateConductorAssignmentRequest request,
        CancellationToken cancellationToken = default)
    {
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);

        var staff = await _db.StaffMembers
            .Include(item => item.User)
            .SingleOrDefaultAsync(item => item.UserId == request.StaffUserId, cancellationToken);
        if (staff == null || staff.Role != StaffRole.Conductor || !staff.IsActive || !staff.User.IsActive)
            throw new TravelException(404, "ConductorNotFound", "An active conductor profile was not found.");

        var run = await _db.TrainRuns
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .SingleOrDefaultAsync(item => item.Id == request.TrainRunId, cancellationToken);
        if (run == null)
            throw new TravelException(404, "TripRunNotFound", "Train run not found.");
        if (run.Status is TrainRunStatus.Cancelled or TrainRunStatus.Completed)
            throw new TravelException(422, "TripRunUnavailable", "A cancelled or completed run cannot receive a conductor assignment.");

        var carriages = await _db.Carriages
            .Where(item => item.TrainId == run.TrainSchedule.TrainId)
            .OrderBy(item => item.Number)
            .ToListAsync(cancellationToken);
        if (carriages.Count == 0)
            throw new TravelException(422, "TrainHasNoCarriages", "The train of this run has no carriages.");

        var carriageIds = carriages.Select(item => item.Id).ToList();

        if (await _db.ConductorAssignments.AnyAsync(
                item => item.TrainRunId == run.Id && carriageIds.Contains(item.CarriageId),
                cancellationToken))
        {
            throw new TravelException(409, "CarriageAlreadyAssigned", "One or more carriages of this run already have a conductor.");
        }

        if (await _db.ConductorAssignments.AnyAsync(
                item => item.TrainRunId == run.Id && item.StaffUserId == staff.UserId,
                cancellationToken))
        {
            throw new TravelException(409, "ConductorAlreadyAssigned", "This conductor already has an assignment for the selected run.");
        }

        var assignments = carriages.Select(carriage => new ConductorAssignment
        {
            StaffUserId = staff.UserId,
            TrainRunId = run.Id,
            CarriageId = carriage.Id
        }).ToList();

        await _db.ConductorAssignments.AddRangeAsync(assignments, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        // carriages و assignments بنفس الترتيب
        return assignments.Select((assignment, index) => new ConductorAssignmentDto(
            assignment.Id,
            staff.UserId,
            staff.EmployeeCode,
            run.Id,
            run.TrainSchedule.Train.Number,
            run.TravelDate,
            assignment.CarriageId,
            carriages[index].Number)).ToList();
    }

    public async Task<ConductorAssignmentDto> CreateConductorAssignmentAsync(
        CreateConductorAssignmentRequest request,
        CancellationToken cancellationToken = default)
    {
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        var staff = await _db.StaffMembers
            .Include(item => item.User)
            .SingleOrDefaultAsync(item => item.UserId == request.StaffUserId, cancellationToken);
        if (staff == null || staff.Role != StaffRole.Conductor || !staff.IsActive || !staff.User.IsActive)
            throw new TravelException(404, "ConductorNotFound", "An active conductor profile was not found.");

        var run = await _db.TrainRuns
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .SingleOrDefaultAsync(item => item.Id == request.TrainRunId, cancellationToken);
        if (run == null)
            throw new TravelException(404, "TripRunNotFound", "Train run not found.");
        if (run.Status is TrainRunStatus.Cancelled or TrainRunStatus.Completed)
            throw new TravelException(422, "TripRunUnavailable", "A cancelled or completed run cannot receive a conductor assignment.");

        if (request.CarriageId is not Guid carriageId)
            throw new TravelException(400, "CarriageRequired", "CarriageId is required for a single-carriage assignment.");

        var carriage = await _db.Carriages.SingleOrDefaultAsync(
            item => item.Id == carriageId,
            cancellationToken);

        if (carriage == null || carriage.TrainId != run.TrainSchedule.TrainId)
            throw new TravelException(400, "CarriageNotOnTrain", "The carriage does not belong to the train assigned to this run.");

        if (await _db.ConductorAssignments.AnyAsync(
                item => item.TrainRunId == run.Id && item.CarriageId == carriage.Id,
                cancellationToken))
        {
            throw new TravelException(409, "CarriageAlreadyAssigned", "This carriage already has a conductor for the selected run.");
        }

        if (await _db.ConductorAssignments.AnyAsync(
                item => item.TrainRunId == run.Id && item.StaffUserId == staff.UserId,
                cancellationToken))
        {
            throw new TravelException(409, "ConductorAlreadyAssigned", "This conductor already has an assignment for the selected run.");
        }

        var assignment = new ConductorAssignment
        {
            StaffUserId = staff.UserId,
            TrainRunId = run.Id,
            CarriageId = carriage.Id
        };
        await _db.ConductorAssignments.AddAsync(assignment, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new ConductorAssignmentDto(
            assignment.Id,
            staff.UserId,
            staff.EmployeeCode,
            run.Id,
            run.TrainSchedule.Train.Number,
            run.TravelDate,
            carriage.Id,
            carriage.Number);
    }

    public async Task<ConductorAssignmentDto> GetConductorAssignmentAsync(
        Guid assignmentId,
        CancellationToken cancellationToken = default)
    {
        var assignment = await _db.ConductorAssignments.AsNoTracking()
            .Include(item => item.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(item => item.Carriage)
            .SingleOrDefaultAsync(item => item.Id == assignmentId, cancellationToken);
        if (assignment == null)
            throw new TravelException(404, "ConductorAssignmentNotFound", "Conductor assignment not found.");

        var employeeCode = await _db.StaffMembers.AsNoTracking()
            .Where(item => item.UserId == assignment.StaffUserId)
            .Select(item => item.EmployeeCode)
            .SingleAsync(cancellationToken);
        return new ConductorAssignmentDto(
            assignment.Id,
            assignment.StaffUserId,
            employeeCode,
            assignment.TrainRunId,
            assignment.TrainRun.TrainSchedule.Train.Number,
            assignment.TrainRun.TravelDate,
            assignment.CarriageId,
            assignment.Carriage.Number);
    }

    private static StaffRole ParseStaffRole(string value)
    {
        if (!Enum.TryParse<StaffRole>(value, true, out var role) ||
            role is not (StaffRole.Cashier or StaffRole.Conductor))
        {
            throw new TravelException(400, "InvalidStaffRole", "Staff role must be Cashier or Conductor.");
        }

        return role;
    }
}
