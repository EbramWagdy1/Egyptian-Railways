using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Represents a temporary real-time lock on a seat during booking.</summary>
    /// <remarks>The hold is pushed to other users over real-time messaging and expires at the configured hold deadline.</remarks>
    public class SeatHold : Entity
    {
        public Guid TrainRunId { get; set; }
        public Guid SeatId { get; set; }
        public Guid UserId { get; set; }
        public Guid? FromRouteStopId { get; set; }
        public Guid? ToRouteStopId { get; set; }
        public DateTime ExpiresAtUtc { get; set; }

        public TrainRun TrainRun { get; set; } = null!;
        public Seat Seat { get; set; } = null!;
    }

}
