using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public sealed class StaffAuthenticationService
{
    private readonly AppDbContext _db;
    private readonly IUserRepository _userRepository;
    private readonly TokenService _tokenService;

    public StaffAuthenticationService(
        AppDbContext db,
        IUserRepository userRepository,
        TokenService tokenService)
    {
        _db = db;
        _userRepository = userRepository;
        _tokenService = tokenService;
    }

    public async Task<StaffLoginResponse> LoginAsync(
        StaffLoginRequest request,
        CancellationToken cancellationToken = default)
    {
        var employeeCode = request.EmployeeCode.Trim().ToUpperInvariant();
        var staff = await _db.StaffMembers
            .Include(item => item.User)
            .Include(item => item.HomeStation)
            .Include(item => item.TicketWindow)
            .SingleOrDefaultAsync(item => item.EmployeeCode == employeeCode, cancellationToken);

        if (staff == null ||
            !staff.IsActive ||
            !staff.User.IsActive ||
            !await _userRepository.CheckPasswordForSignInAsync(staff.User, request.Password))
        {
            throw new TravelException(401, "InvalidCredentials", "Employee code or password is incorrect.");
        }

        var requestedRole = staff.Role;
        if (!string.IsNullOrWhiteSpace(request.Role))
        {
            if (!Enum.TryParse<StaffRole>(request.Role, true, out var explicitRole) ||
                explicitRole is not (StaffRole.Cashier or StaffRole.Conductor))
                throw new TravelException(400, "InvalidStaffRole", "Role must be Cashier or Conductor.");
            requestedRole = explicitRole;
        }

        var roleName = requestedRole.ToString();
        var assignedRoles = await _userRepository.GetRolesAsync(staff.User);
        if (staff.Role != requestedRole || !assignedRoles.Contains(roleName, StringComparer.Ordinal))
            throw new TravelException(403, "RoleMismatch", "The selected role does not match this staff account.");

        if (request.StationId.HasValue &&
            request.StationId.Value != staff.HomeStationId)
            throw new TravelException(403, "StaffNotAssigned", "This staff member is not assigned to the selected station.");
        if (!staff.HomeStation.IsActive)
            throw new TravelException(403, "StaffNotAssigned", "This staff member's station is inactive.");

        if (requestedRole == StaffRole.Cashier)
        {
            if (!request.StationId.HasValue ||
                request.WindowId != staff.TicketWindowId ||
                staff.TicketWindow == null ||
                !staff.TicketWindow.IsActive ||
                staff.TicketWindow.StationId != staff.HomeStationId)
            {
                throw new TravelException(403, "StaffNotAssigned", "This cashier is not assigned to the selected active window.");
            }

            var openShift = await _db.CashierShifts
                .SingleOrDefaultAsync(shift =>
                    shift.CashierUserId == staff.UserId &&
                    shift.TicketWindowId == staff.TicketWindowId &&
                    shift.ClosedAtUtc == null,
                    cancellationToken);
            if (openShift == null)
            {
                var previousShiftCash = await _db.CashierShifts.AsNoTracking()
                    .Where(shift =>
                        shift.CashierUserId == staff.UserId &&
                        shift.TicketWindowId == staff.TicketWindowId &&
                        shift.ClosedAtUtc != null &&
                        shift.CountedCash != null)
                    .OrderByDescending(shift => shift.ClosedAtUtc)
                    .Select(shift => (decimal?)shift.CountedCash)
                    .FirstOrDefaultAsync(cancellationToken) ?? 0m;
                openShift = new CashierShift
                {
                    CashierUserId = staff.UserId,
                    StationId = staff.HomeStationId,
                    TicketWindowId = staff.TicketWindowId!.Value,
                    OpenedAtUtc = DateTime.UtcNow,
                    OpeningCash = previousShiftCash
                };
                await _db.CashierShifts.AddAsync(openShift, cancellationToken);
                await _db.SaveChangesAsync(cancellationToken);
            }
        }
        else if (request.WindowId.HasValue)
        {
            throw new TravelException(403, "StaffNotAssigned", "A conductor cannot sign in to a cashier window.");
        }

        var tokens = await _tokenService.CreateTokenPairAsync(staff.User);
        return new StaffLoginResponse(
            tokens.AccessToken,
            tokens.RefreshToken,
            roleName,
            staff.HomeStationId,
            staff.TicketWindowId);
    }
}
