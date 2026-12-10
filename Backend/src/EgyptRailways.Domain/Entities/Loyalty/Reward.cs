using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Loyalty
{
    /// <summary>Defines a loyalty reward available for point redemption.</summary>
    /// <remarks>Rewards include seat-priority or early-booking benefits and track point cost and active availability.</remarks>
    public class Reward : Entity
    {
        public string Code { get; set; } = string.Empty;        // "SEAT_PRIORITY", "EARLY_BOOKING_24H"
        public string TitleAr { get; set; } = string.Empty;
        public string TitleEn { get; set; } = string.Empty;
        public RewardType Type { get; set; }
        public int PointsCost { get; set; }
        public int ValidForDays { get; set; }
        public bool IsActive { get; set; } = true;
    }

}
