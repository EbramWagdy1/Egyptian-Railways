using System.Security.Claims;
using EgyptRailways.Application.DTOs.AccountDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

/// <summary>Exposes the signed-in passenger's account and loyalty operations.</summary>
[ApiController]
[Route("api/accounts")]
[Authorize(Roles = "Passenger")]
public sealed class AccountsController : ControllerBase
{
    private readonly IAccountService _accountService;
    private readonly IRewardsService _rewardsService;

    public AccountsController(IAccountService accountService, IRewardsService rewardsService)
    {
        _accountService = accountService;
        _rewardsService = rewardsService;
    }

    /// <summary>Gets the current passenger's profile, rewards balance, tier, and saved passenger count.</summary>
    /// <returns>The account summary for the current passenger.</returns>
    /// <response code="200">The account summary was retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="404">The current passenger's account was not found.</response>
    [HttpGet("me")]
    [ProducesResponseType(typeof(ApiResponse<AccountSummaryDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetMe(CancellationToken cancellationToken)
    {
        var result = await _accountService.GetSummaryAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<AccountSummaryDto> { Message = "Account summary retrieved successfully.", Data = result });
    }

    /// <summary>Updates the current passenger's name and contact details.</summary>
    /// <param name="request">The updated account profile details.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>The updated account profile details.</returns>
    /// <response code="200">The account profile was updated successfully.</response>
    /// <response code="400">The request body is invalid or missing required fields.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="409">The updated email or phone number is already in use by another account.</response>
    [HttpPut("me/profile")]
    [ProducesResponseType(typeof(ApiResponse<AccountProfileDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> UpdateProfile(
        [FromBody] UpdateAccountProfileRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _accountService.UpdateProfileAsync(
            GetUserId(),
            request,
            cancellationToken);
        return Ok(new ApiResponse<AccountProfileDto> { Message = "Account profile updated successfully.", Data = result });
    }

    /// <summary>Gets or creates the current passenger's shareable referral code.</summary>
    /// <returns>The referral code associated with the current passenger.</returns>
    /// <response code="200">The referral code was retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    [HttpGet("me/referral-code")]
    [ProducesResponseType(typeof(ApiResponse<ReferralCodeDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> GetReferralCode(CancellationToken cancellationToken)
    {
        var result = await _accountService.GetReferralCodeAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<ReferralCodeDto> { Message = "Referral code retrieved successfully.", Data = result });
    }

    /// <summary>Gets the reward catalog, current tier progress, and active reward benefits.</summary>
    /// <returns>The rewards overview for the current passenger.</returns>
    /// <response code="200">The rewards overview was retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    [HttpGet("me/rewards")]
    [ProducesResponseType(typeof(ApiResponse<RewardsOverviewDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> GetRewards(CancellationToken cancellationToken)
    {
        var result = await _rewardsService.GetOverviewAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<RewardsOverviewDto> { Message = "Rewards overview retrieved successfully.", Data = result });
    }

    /// <summary>Redeems loyalty points for one available reward benefit.</summary>
    /// <param name="code">The unique code of the reward to redeem.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>The details of the redeemed reward benefit.</returns>
    /// <response code="200">The reward was redeemed successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="404">The specified reward code does not exist or is not available for redemption.</response>
    /// <response code="409">The caller does not have enough loyalty points to redeem the specified reward.</response>
    [HttpPost("me/rewards/{code}/redeem")]
    [ProducesResponseType(typeof(ApiResponse<RewardRedemptionDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> RedeemReward(string code, CancellationToken cancellationToken)
    {
        var result = await _rewardsService.RedeemAsync(
            GetUserId(),
            code,
            cancellationToken);
        return Ok(new ApiResponse<RewardRedemptionDto> { Message = "Reward redeemed successfully.", Data = result });
    }

    /// <summary>Deletes one of the current passenger's saved passenger profiles.</summary>
    /// <remarks>Tickets already booked keep their own passenger snapshot, so deleting a saved profile does not affect existing bookings.</remarks>
    /// <param name="id">The ID of the saved passenger profile to delete.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>A success message when the saved passenger is deleted.</returns>
    /// <response code="200">The saved passenger was deleted successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to delete the saved passenger.</response>
    /// <response code="404">The saved passenger was not found or does not belong to the current passenger.</response>
    [HttpDelete("me/passengers/{id:guid}")]
    [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> DeleteSavedPassenger(Guid id, CancellationToken cancellationToken)
    {
        await _accountService.DeleteSavedPassengerAsync(GetUserId(), id, cancellationToken);
        return Ok(new ApiResponse<string>
        {
            Data = string.Empty,
            Message = "Saved passenger deleted successfully."
        });
    }

    /// <summary>Deletes the current passenger's account. The account is deactivated and cannot be used to sign in again.</summary>
    /// <param name="request">The current password used to confirm the deletion.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>A success message when the account is deactivated.</returns>
    /// <response code="200">The account was deleted successfully.</response>
    /// <response code="400">The password is incorrect or the request body is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to delete the account.</response>
    /// <response code="404">The account was not found.</response>
    [HttpDelete("me")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> DeleteMe(
        [FromBody] DeleteAccountRequest request,
        CancellationToken cancellationToken)
    {
        await _accountService.DeleteAccountAsync(GetUserId(), request, cancellationToken);
        return Ok(new ApiResponse<string>
        {
            Data = string.Empty,
            Message = "Account deleted successfully."
        });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
