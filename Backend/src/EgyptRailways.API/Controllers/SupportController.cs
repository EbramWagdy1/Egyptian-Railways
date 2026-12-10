using System.Security.Claims;
using EgyptRailways.Application.DTOs.SupportDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Authorize(Roles = "Passenger")]
[Route("api/support")]
public sealed class SupportController : ControllerBase
{
    private readonly SupportService _supportService;

    public SupportController(SupportService supportService)
    {
        _supportService = supportService;
    }

    /// <summary>
    /// Submits a complaint on behalf of the authenticated user.
    /// </summary>
    /// <param name="request">The complaint submission request.</param>
    /// <param name="cancellationToken">The cancellation token.</param>
    /// <returns>An IActionResult containing the submitted complaint details.</returns>
    /// <response code="201">Complaint submitted successfully.</response>
    /// <response code="400">Invalid complaint type or request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="404">Ticket not found for the authenticated user.</response>
    [HttpPost("complaints")]
    [ProducesResponseType(typeof(ApiResponse<ComplaintDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> SubmitComplaint(
        [FromBody] SubmitComplaintRequest request,
        CancellationToken cancellationToken)
    {
        var complaint = await _supportService.SubmitComplaintAsync(
            GetUserId(), request, cancellationToken);
        return StatusCode(StatusCodes.Status201Created,
            new ApiResponse<ComplaintDto> { Message = "Complaint submitted successfully.", Data = complaint });
    }

    /// <summary>
    /// Retrieves the list of complaints submitted by the authenticated user.
    /// </summary>
    /// <param name="cancellationToken">The cancellation token.</param>
    /// <returns>An IActionResult containing the list of complaints.</returns>
    /// <response code="200">Complaints retrieved successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    [HttpGet("complaints")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<ComplaintDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> GetComplaints(CancellationToken cancellationToken)
    {
        var complaints = await _supportService.GetComplaintsAsync(
            GetUserId(), cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<ComplaintDto>> { Message = "Complaints retrieved successfully.", Data = complaints });
    }

    /// <summary>
    /// Retrieves the support chat conversation for the authenticated user, creating a new conversation if one does not exist.
    /// </summary>
    /// <param name="cancellationToken">The cancellation token.</param>
    /// <returns>An IActionResult containing the support chat conversation.</returns>
    /// <response code="200">Support chat conversation retrieved successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    [HttpGet("chat")]
    [ProducesResponseType(typeof(ApiResponse<SupportConversationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> GetChat(CancellationToken cancellationToken)
    {
        var chat = await _supportService.GetOrCreateChatAsync(
            GetUserId(), cancellationToken);
        return Ok(new ApiResponse<SupportConversationDto> { Message = "Support chat conversation retrieved successfully.", Data = chat });
    }

    /// <summary>
    /// Sends a message in the support chat conversation for the authenticated user.
    /// </summary>
    /// <param name="request">The request containing the message to send.</param>
    /// <param name="cancellationToken">The cancellation token.</param>
    /// <returns>An IActionResult containing the updated support chat conversation.</returns>
    /// <response code="200">Message sent successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    [HttpPost("chat/messages")]
    [ProducesResponseType(typeof(ApiResponse<SupportConversationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> SendChatMessage(
        [FromBody] SendSupportMessageRequest request,
        CancellationToken cancellationToken)
    {
        var chat = await _supportService.SendChatMessageAsync(
            GetUserId(), request, cancellationToken);
        return Ok(new ApiResponse<SupportConversationDto> { Message = "Message sent successfully.", Data = chat });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
