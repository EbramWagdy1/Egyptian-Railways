using AutoMapper;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

/// <summary>Administrator-only passenger and staff account management.</summary>
[ApiController]
[Route("api/admin")]
[Authorize(Roles = "Administrator")]
public sealed class AdminController : ControllerBase
{
    private readonly UserService _userService;
    private readonly StaffAdministrationService _staffService;
    private readonly AuthService _authService;
    private readonly IMapper _mapper;

    public AdminController(
        UserService userService,
        StaffAdministrationService staffService,
        AuthService authService,
        IMapper mapper)
    {
        _userService = userService;
        _staffService = staffService;
        _authService = authService;
        _mapper = mapper;
    }

    /// <summary>Lists all passenger accounts, including deactivated accounts.</summary>
    /// <returns>A list of passenger accounts.</returns>
    /// <response code="200">Passenger accounts retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpGet("passengers")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AdminPassengerDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> GetPassengers(CancellationToken cancellationToken)
    {
        var users = await _userService.GetAllByRoleAsync(
            UserRole.Passenger.ToString(),
            cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<AdminPassengerDto>>
        {
            Message = "Passenger accounts retrieved successfully.",
            Data = _mapper.Map<IReadOnlyList<AdminPassengerDto>>(users)
        });
    }

    /// <summary>Creates a passenger account and sends its email-confirmation code.</summary>
    /// <remarks>Creates a new passenger account with the provided details. The account will be inactive until the email is confirmed. Only <c>Administrator</c> users can access this endpoint.</remarks>
    /// <param name="request">The passenger account details.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>The created passenger account details.</returns>
    /// <response code="201">Passenger account created successfully.</response>
    /// <response code="400">The request is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    /// <response code="409">A passenger account with the same email or username already exists.</response>
    [HttpPost("passengers")]
    [ProducesResponseType(typeof(ApiResponse<AdminPassengerDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> CreatePassenger(
        [FromBody] CreatePassengerRequest request,
        CancellationToken cancellationToken)
    {
        var user = await _userService.CreatePassengerAsync(request, cancellationToken);
        if (user == null)
            return BadRequest(new ApiErrorResponse { Message = "Passenger account creation failed." });

        await _authService.SendSignupOtpAsync(user);
        return CreatedAtAction(
            nameof(GetPassenger),
            new { userId = user.Id },
            new ApiResponse<AdminPassengerDto> { Message = "Passenger account created successfully.", Data = _mapper.Map<AdminPassengerDto>(user) });
    }

    /// <summary>Gets a passenger account by identifier.</summary>
    /// <remarks>Retrieves the details of a passenger account by its unique identifier. Only <c>Administrator</c> users can access this endpoint.</remarks>
    /// <param name="userId">The unique identifier of the passenger account.</param>
    /// <returns>The passenger account details.</returns>
    /// <response code="200">Passenger account retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    /// <response code="404">Passenger account not found.</response>
    /// <response code="401">The caller is not authenticated.</response>
    [HttpGet("passengers/{userId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<AdminPassengerDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetPassenger(Guid userId)
    {
        var user = await _userService.GetByIdAsync(userId);
        if (user == null || !await HasPassengerRoleAsync(user))
            return NotFound(new ApiErrorResponse { Message = "Passenger account not found." });

        return Ok(new ApiResponse<AdminPassengerDto> { Message = "Passenger account retrieved successfully.", Data = _mapper.Map<AdminPassengerDto>(user) });
    }

    /// <summary>Updates a passenger's profile and active state.</summary>
    /// <remarks>Updates the details of a passenger account, including email, phone number, and active state. Only <c>Administrator</c> users can access this endpoint.</remarks>
    /// <param name="userId">The unique identifier of the passenger account.</param>
    /// <param name="request">The updated passenger account details.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>The updated passenger account details.</returns>
    /// <response code="200">Passenger account updated successfully.</response>
    /// <response code="400">The request is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    /// <response code="404">Passenger account not found.</response>
    /// <response code="409">A passenger account with the same email or username already exists.</response>
    [HttpPut("passengers/{userId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<AdminPassengerDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> UpdatePassenger(
        Guid userId,
        [FromBody] UpdatePassengerRequest request,
        CancellationToken cancellationToken)
    {
        var existingUser = await _userService.GetByIdAsync(userId);
        if (existingUser == null || !await HasPassengerRoleAsync(existingUser))
            return NotFound(new ApiErrorResponse { Message = "Passenger account not found." });

        var emailChanged = !string.Equals(
            existingUser.Email,
            request.Email.Trim(),
            StringComparison.OrdinalIgnoreCase);
        var updatedUser = await _userService.UpdatePassengerAsync(userId, request, cancellationToken);
        if (updatedUser == null)
            return NotFound(new ApiErrorResponse { Message = "Passenger account not found." });

        if (emailChanged)
            await _authService.SendSignupOtpAsync(updatedUser);

        return Ok(new ApiResponse<AdminPassengerDto> { Message = "Passenger account updated successfully.", Data = _mapper.Map<AdminPassengerDto>(updatedUser) });
    }

    /// <summary>Deactivates a passenger account without removing its booking history.</summary>
    /// <remarks>Deactivates a passenger account, preventing the user from logging in or making new bookings. The account's booking history will remain intact. Only <c>Administrator</c> users can access this endpoint.</remarks>
    /// <param name="userId">The unique identifier of the passenger account.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>No content.</returns>
    /// <response code="204">Passenger account deactivated successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    /// <response code="404">Passenger account not found.</response>
    [HttpDelete("passengers/{userId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> DeactivatePassenger(
        Guid userId,
        CancellationToken cancellationToken)
    {
        if (!await _userService.DeactivatePassengerAsync(userId, cancellationToken))
            return NotFound(new ApiErrorResponse { Message = "Passenger account not found." });

        return NoContent();
    }

    /// <summary>Lists cashier profiles, including deactivated accounts.</summary>
    /// <returns>A list of cashier profiles.</returns>
    /// <response code="200">Cashier profiles retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpGet("cashiers")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<StaffProfileDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> GetCashiers(CancellationToken cancellationToken)
    {
        var staff = await _staffService.GetStaffByRoleAsync(StaffRole.Cashier, cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<StaffProfileDto>> { Message = "Cashier profiles retrieved successfully.", Data = staff });
    }

    /// <summary>Lists conductor profiles, including deactivated accounts.</summary>
    /// <returns>A list of conductor profiles.</returns>
    /// <response code="200">Conductor profiles retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpGet("conductors")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<StaffProfileDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> GetConductors(CancellationToken cancellationToken)
    {
        var staff = await _staffService.GetStaffByRoleAsync(StaffRole.Conductor, cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<StaffProfileDto>> { Message = "Conductor profiles retrieved successfully.", Data = staff });
    }

    private async Task<bool> HasPassengerRoleAsync(User user)
    {
        var roles = await _userService.GetRolesAsync(user);
        return roles.Contains(UserRole.Passenger.ToString(), StringComparer.Ordinal);
    }
}
