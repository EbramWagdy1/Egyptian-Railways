using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.AccountDTOs;

/// <summary>Account profile, loyalty progress, and saved passenger count for the signed-in passenger.</summary>
public sealed record AccountSummaryDto(
    string FullName,
    string Email,
    string PhoneNumber,
    int Points,
    int LifetimePoints,
    string Tier,
    int? NextTierTarget,
    int? PointsToNextTier,
    int SavedPassengerCount);

/// <summary>Fields a passenger may update on their own profile.</summary>
public sealed record UpdateAccountProfileRequest
{
    /// <summary>Passenger's full name.</summary>
    [Required, StringLength(120, MinimumLength = 2)]
    public required string FullName { get; init; }

    /// <summary>Passenger's contact email.</summary>
    [Required, EmailAddress, StringLength(256)]
    public required string Email { get; init; }

    /// <summary>Passenger's contact phone number.</summary>
    [Required, Phone, StringLength(32, MinimumLength = 7)]
    public required string PhoneNumber { get; init; }
}

/// <summary>Profile fields returned after an account profile update.</summary>
public sealed record AccountProfileDto(
    string FullName,
    string Email,
    string PhoneNumber,
    bool EmailConfirmationRequired);

/// <summary>Referral code a passenger can share with a friend.</summary>
public sealed record ReferralCodeDto(string Code);

/// <summary>One active reward available for loyalty-point redemption.</summary>
public sealed record RewardCatalogItemDto(
    string Code,
    string TitleAr,
    string TitleEn,
    string Type,
    int PointsCost,
    int ValidForHours,
    bool CanRedeem,
    int PointsMissing);

/// <summary>A time-limited reward benefit currently held by the passenger.</summary>
public sealed record ActiveRewardBenefitDto(
    Guid Id,
    string Code,
    string TitleAr,
    string TitleEn,
    string Type,
    DateTimeOffset ExpiresAtUtc);

/// <summary>Available loyalty rewards, active benefits, balance, and tier progress.</summary>
public sealed record RewardsOverviewDto(
    int Points,
    int LifetimePoints,
    string Tier,
    int? NextTierTarget,
    int? PointsToNextTier,
    IReadOnlyList<RewardCatalogItemDto> Rewards,
    IReadOnlyList<ActiveRewardBenefitDto> ActiveBenefits);

/// <summary>Details of a newly redeemed reward benefit.</summary>
public sealed record RewardRedemptionDto(
    Guid Id,
    string Code,
    string TitleAr,
    string TitleEn,
    int PointsSpent,
    DateTimeOffset ExpiresAtUtc,
    int RemainingPoints);

/// <summary>Confirmation required before a passenger deletes their own account.</summary>
public sealed record DeleteAccountRequest
{
    /// <summary>The current password, required to confirm the deletion.</summary>
    [Required, StringLength(256, MinimumLength = 1)]
    public required string Password { get; init; }
}