using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Loyalty
{
    /// <summary>Records every addition or deduction to a user's loyalty balance.</summary>
    /// <remarks>The reference ID identifies the trip, rating, reward, or administrative action associated with the change.</remarks>
    public class PointTransaction : Entity
    {
        public Guid UserId { get; set; }
        public int Points { get; set; }                         // +20 trip, -300 reward
        public PointReason Reason { get; set; }
        public string? ReferenceId { get; set; }
    }
}
