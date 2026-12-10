using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Loyalty
{
    /// <summary>Stores a user's loyalty points and tier.</summary>
    /// <remarks>This entity is one-to-one with the application user and is identified by the same user ID.</remarks>
    public class LoyaltyAccount
    {
        public Guid UserId { get; set; }
        public int Points { get; set; }
        public int LifetimePoints { get; set; }
        public LoyaltyTier Tier { get; set; } = LoyaltyTier.Silver;

        public User User { get; set; } = null!;

        public void UpdateTier() => Tier = LoyaltyTierRules.GetTier(LifetimePoints);
    }
}
