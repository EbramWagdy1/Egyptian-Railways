using System.Security.Claims;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

/// <summary>Conductor assigned-run dashboard, passenger validation, and incident note endpoints.</summary>
[ApiController]
[Authorize(Roles = "Conductor")]
[Route("api/conductor")]
public sealed class ConductorController : ControllerBase
{
    private readonly ConductorService _conductorService;

    public ConductorController(ConductorService conductorService)
    {
        _conductorService = conductorService;
    }

    /// <summary>Returns the conductor's current assigned run, carriage, and passenger counts.</summary>
    [HttpGet("trip-runs/current")]
    [ProducesResponseType(typeof(ApiResponse<ConductorDashboardDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> CurrentTrip(CancellationToken cancellationToken)
    {
        var dashboard = await _conductorService.GetCurrentTripAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<ConductorDashboardDto> { Message = "Current trip retrieved successfully.", Data = dashboard });
    }

    /// <summary>Validates an onboard QR code or a ticket selected from manual booking lookup.</summary>
    [HttpPost("scans")]
    [ProducesResponseType(typeof(ApiResponse<ConductorScanDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> Scan(
        [FromBody] ConductorScanRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _conductorService.ScanAsync(GetUserId(), request, cancellationToken);
        return Ok(new ApiResponse<ConductorScanDto> { Message = "Scan completed successfully.", Data = result });
    }

    /// <summary>Lists passengers assigned to the conductor's carriage, with optional status filtering.</summary>
    [HttpGet("trip-runs/{tripRunId:guid}/carriages/{carriageNumber:int}/passengers")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<ConductorPassengerDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> Passengers(
        Guid tripRunId,
        int carriageNumber,
        [FromQuery] string status = "all",
        CancellationToken cancellationToken = default)
    {
        var passengers = await _conductorService.GetPassengersAsync(
            GetUserId(),
            tripRunId,
            carriageNumber,
            status,
            cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<ConductorPassengerDto>> { Message = "Passengers retrieved successfully.", Data = passengers });
    }

    /// <summary>Looks up the tickets in a booking for the conductor's assigned train and carriage.</summary>
    [HttpGet("bookings")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<ConductorTicketSummaryDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> FindBooking(
        [FromQuery] Guid tripRunId,
        [FromQuery] string reference,
        CancellationToken cancellationToken)
    {
        var tickets = await _conductorService.FindBookingAsync(
            GetUserId(),
            tripRunId,
            reference,
            cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<ConductorTicketSummaryDto>> { Message = "Tickets retrieved successfully.", Data = tickets });
    }

    /// <summary>Returns ticket and outstanding-fine details within the conductor's assigned carriage.</summary>
    [HttpGet("tickets/{ticketId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<ConductorTicketDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Ticket(Guid ticketId, CancellationToken cancellationToken)
    {
        var ticket = await _conductorService.GetTicketAsync(GetUserId(), ticketId, cancellationToken);
        return Ok(new ApiResponse<ConductorTicketDto> { Message = "Ticket retrieved successfully.", Data = ticket });
    }

    /// <summary>Saves an incident note for the conductor's assigned train and optional ticket.</summary>
    [HttpPost("notes")]
    [ProducesResponseType(typeof(ApiResponse<ConductorNoteDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> CreateNote(
        [FromBody] CreateConductorNoteRequest request,
        CancellationToken cancellationToken)
    {
        var note = await _conductorService.CreateNoteAsync(GetUserId(), request, cancellationToken);
        return CreatedAtAction(
            nameof(GetNote),
            new { noteId = note.Id },
            new ApiResponse<ConductorNoteDto> { Message = "Note created successfully.", Data = note });
    }

    /// <summary>Reads a saved incident note within the conductor's assigned run and carriage.</summary>
    [HttpGet("notes/{noteId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<ConductorNoteDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetNote(Guid noteId, CancellationToken cancellationToken)
    {
        var note = await _conductorService.GetNoteAsync(GetUserId(), noteId, cancellationToken);
        return Ok(new ApiResponse<ConductorNoteDto> { Message = "Note retrieved successfully.", Data = note });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
