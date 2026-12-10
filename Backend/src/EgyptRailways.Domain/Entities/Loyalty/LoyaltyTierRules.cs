namespace EgyptRailways.Domain.Entities.Loyalty;

public static class LoyaltyTierRules
{
    public const int GoldThreshold = 500;
    public const int PlatinumThreshold = 1500;

    public static LoyaltyTier GetTier(int lifetimePoints) =>
        lifetimePoints switch
        {
            >= PlatinumThreshold => LoyaltyTier.Platinum,
            >= GoldThreshold => LoyaltyTier.Gold,
            _ => LoyaltyTier.Silver
        };

    public static int? GetNextTierTarget(int lifetimePoints) =>
        lifetimePoints switch
        {
            >= PlatinumThreshold => null,
            >= GoldThreshold => PlatinumThreshold,
            _ => GoldThreshold
        };
}
