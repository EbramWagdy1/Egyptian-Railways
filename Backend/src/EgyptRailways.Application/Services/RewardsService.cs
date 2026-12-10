using System.Data;
using EgyptRailways.Application.DTOs.AccountDTOs;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public interface IRewardsService
{
    Task<RewardsOverviewDto> GetOverviewAsync(Guid userId, CancellationToken cancellationToken);
    Task<RewardRedemptionDto> RedeemAsync(
        Guid userId,
        string code,
        CancellationToken cancellationToken);
}

public sealed class RewardsService : IRewardsService
{
    private readonly AppDbContext _db;

    public RewardsService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<RewardsOverviewDto> GetOverviewAsync(
        Guid userId,
        CancellationToken cancellationToken)
    {
        var account = await (
            from user in _db.Users.AsNoTracking()
            where user.Id == userId
            join loyaltyAccount in _db.LoyaltyAccounts.AsNoTracking()
                on user.Id equals loyaltyAccount.UserId into accounts
            from loyaltyAccount in accounts.DefaultIfEmpty()
            select new
            {
                Points = loyaltyAccount == null ? 0 : loyaltyAccount.Points,
                LifetimePoints = loyaltyAccount == null ? 0 : loyaltyAccount.LifetimePoints
            }).SingleOrDefaultAsync(cancellationToken);
        if (account == null)
            throw new TravelException(404, "AccountNotFound", "Account not found.");

        var points = account.Points;
        var lifetimePoints = account.LifetimePoints;
        var nextTierTarget = LoyaltyTierRules.GetNextTierTarget(lifetimePoints);
        var now = DateTime.UtcNow;

        var rewards = await _db.Rewards.AsNoTracking()
            .Where(reward => reward.IsActive)
            .OrderBy(reward => reward.PointsCost)
            .Select(reward => new RewardCatalogItemDto(
                reward.Code,
                reward.TitleAr,
                reward.TitleEn,
                reward.Type.ToString(),
                reward.PointsCost,
                reward.ValidForDays * 24,
                points >= reward.PointsCost,
                Math.Max(0, reward.PointsCost - points)))
            .ToListAsync(cancellationToken);

        var activeBenefits = await _db.RewardRedemptions.AsNoTracking()
            .Where(benefit =>
                benefit.UserId == userId &&
                benefit.UsedAtUtc == null &&
                benefit.ExpiredAtUtc == null &&
                benefit.ExpiresAtUtc > now)
            .OrderBy(benefit => benefit.ExpiresAtUtc)
            .Select(benefit => new ActiveRewardBenefitDto(
                benefit.Id,
                benefit.Reward.Code,
                benefit.Reward.TitleAr,
                benefit.Reward.TitleEn,
                benefit.Reward.Type.ToString(),
                new DateTimeOffset(benefit.ExpiresAtUtc, TimeSpan.Zero)))
            .ToListAsync(cancellationToken);

        return new RewardsOverviewDto(
            points,
            lifetimePoints,
            LoyaltyTierRules.GetTier(lifetimePoints).ToString(),
            nextTierTarget,
            nextTierTarget - lifetimePoints,
            rewards,
            activeBenefits);
    }

    public async Task<RewardRedemptionDto> RedeemAsync(
        Guid userId,
        string code,
        CancellationToken cancellationToken)
    {
        var normalizedCode = code.Trim().ToUpperInvariant();
        await using var transaction = await _db.Database.BeginTransactionAsync(
            IsolationLevel.Serializable,
            cancellationToken);

        var reward = await _db.Rewards.SingleOrDefaultAsync(
            item => item.Code == normalizedCode && item.IsActive,
            cancellationToken);
        if (reward == null)
            throw new TravelException(404, "RewardNotFound", "The requested reward is not available.");

        var account = await _db.LoyaltyAccounts.SingleOrDefaultAsync(
            item => item.UserId == userId,
            cancellationToken);
        if (account == null)
        {
            account = new LoyaltyAccount { UserId = userId };
            _db.LoyaltyAccounts.Add(account);
        }

        if (account.Points < reward.PointsCost)
        {
            var pointsMissing = reward.PointsCost - account.Points;
            throw new TravelException(
                409,
                "InsufficientPoints",
                $"You need {pointsMissing} more points to redeem this reward.",
                new { pointsMissing });
        }

        var now = DateTime.UtcNow;
        var redemption = new RewardRedemption
        {
            UserId = userId,
            RewardId = reward.Id,
            ExpiresAtUtc = now.AddDays(reward.ValidForDays)
        };
        account.Points -= reward.PointsCost;
        account.UpdateTier();
        _db.RewardRedemptions.Add(redemption);
        _db.PointTransactions.Add(new PointTransaction
        {
            UserId = userId,
            Points = -reward.PointsCost,
            Reason = PointReason.RewardRedemption,
            ReferenceId = redemption.Id.ToString("N")
        });

        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new RewardRedemptionDto(
            redemption.Id,
            reward.Code,
            reward.TitleAr,
            reward.TitleEn,
            reward.PointsCost,
            new DateTimeOffset(redemption.ExpiresAtUtc, TimeSpan.Zero),
            account.Points);
    }
}
