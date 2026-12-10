using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Loyalty
{
    /// <summary>Records a user's redemption of a loyalty reward.</summary>
    /// <remarks>Captures redemption status and the booking or operation in which the reward was applied.</remarks>
    public class RewardRedemption : Entity
    {
        public Guid UserId { get; set; }
        public Guid RewardId { get; set; }
        public DateTime ExpiresAtUtc { get; set; }
        public DateTime? UsedAtUtc { get; set; }
        public DateTime? ExpiredAtUtc { get; set; }
        public Guid? UsedOnBookingId { get; set; }

        public Reward Reward { get; set; } = null!;
    }

}
