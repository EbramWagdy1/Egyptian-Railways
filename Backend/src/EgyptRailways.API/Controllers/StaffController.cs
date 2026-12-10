using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

/// <summary>Staff authentication and administrator-only staff provisioning endpoints.</summary>
[ApiController]
[Route("api/staff")]
public sealed class StaffController : ControllerBase
{
    private readonly StaffAuthenticationService _authenticationService;
    private readonly StaffAdministrationService _administrationService;

    public StaffController(
        StaffAuthenticationService authenticationService,
        StaffAdministrationService administrationService)
    {
        _authenticationService = authenticationService;
        _administrationService = administrationService;
    }

    /// <summary>Signs in a cashier or conductor using their employee code and Identity password.</summary>
    [AllowAnonymous]
    [HttpPost("auth/login")]
    [ProducesResponseType(typeof(ApiResponse<StaffLoginResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> Login(
        [FromBody] StaffLoginRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _authenticationService.LoginAsync(request, cancellationToken);
        return Ok(new ApiResponse<StaffLoginResponse> { Message = "Login successful.", Data = result });
    }

    /// <summary>Creates a staff Identity account and assigns its station and cashier window.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpPost("~/api/admin/staff")]
    [ProducesResponseType(typeof(ApiResponse<StaffProfileDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> CreateStaff(
        [FromBody] CreateStaffRequest request,
        CancellationToken cancellationToken)
    {
        var staff = await _administrationService.CreateStaffAsync(request, cancellationToken);
        return CreatedAtAction(
            nameof(GetStaff),
            new { userId = staff.UserId },
            new ApiResponse<StaffProfileDto> { Message = "Staff created successfully.", Data = staff });
    }

    /// <summary>Gets a staff profile by its user identifier.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpGet("~/api/admin/staff/{userId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<StaffProfileDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetStaff(Guid userId, CancellationToken cancellationToken)
    {
        var staff = await _administrationService.GetStaffAsync(userId, cancellationToken);
        return Ok(new ApiResponse<StaffProfileDto> { Message = "Staff retrieved successfully.", Data = staff });
    }

    /// <summary>Updates a cashier or conductor profile, station assignment, and active state.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpPut("~/api/admin/staff/{userId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<StaffProfileDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> UpdateStaff(
        Guid userId,
        [FromBody] UpdateStaffRequest request,
        CancellationToken cancellationToken)
    {
        var staff = await _administrationService.UpdateStaffAsync(userId, request, cancellationToken);
        return Ok(new ApiResponse<StaffProfileDto> { Message = "Staff updated successfully.", Data = staff });
    }

    /// <summary>Deactivates a cashier or conductor without removing operational history.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpDelete("~/api/admin/staff/{userId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> DeactivateStaff(Guid userId, CancellationToken cancellationToken)
    {
        await _administrationService.DeactivateStaffAsync(userId, cancellationToken);
        return NoContent();
    }

    /// <summary>Assigns a conductor to a train run and carriage.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpPost("~/api/admin/staff/conductor-assignments")]
    [ProducesResponseType(typeof(ApiResponse<ConductorAssignmentDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<ConductorAssignmentDto>>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> CreateConductorAssignment(
    [FromBody] CreateConductorAssignmentRequest request,
    CancellationToken cancellationToken)
    {
        if (request.CarriageId is null)
        {
            var assignments = await _administrationService.CreateConductorAssignmentsForAllCarriagesAsync(
                request,
                cancellationToken);
            return CreatedAtAction(
                nameof(GetConductorAssignment),
                new { assignmentId = assignments[0].Id },
                new ApiResponse<IReadOnlyList<ConductorAssignmentDto>>
                {
                    Message = "Conductor assigned to all carriages successfully.",
                    Data = assignments
                });
        }

        var assignment = await _administrationService.CreateConductorAssignmentAsync(request, cancellationToken);
        return CreatedAtAction(
            nameof(GetConductorAssignment),
            new { assignmentId = assignment.Id },
            new ApiResponse<ConductorAssignmentDto> { Message = "Conductor assignment created successfully.", Data = assignment });
    }

    /// <summary>Gets a conductor assignment by identifier.</summary>
    [Authorize(Roles = "Administrator")]
    [HttpGet("~/api/admin/staff/conductor-assignments/{assignmentId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<ConductorAssignmentDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetConductorAssignment(
        Guid assignmentId,
        CancellationToken cancellationToken)
    {
        var assignment = await _administrationService.GetConductorAssignmentAsync(
            assignmentId,
            cancellationToken);
        return Ok(new ApiResponse<ConductorAssignmentDto> { Message = "Conductor assignment retrieved successfully.", Data = assignment });
    }
}
