using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Stores a platform override for a station stop on a specific run.</summary>
    /// <remarks>Created only when a run differs from the fixed route platform and is unique per run and route stop.</remarks>
    public class TrainRunStop : Entity
    {
        public Guid TrainRunId { get; set; }
        public Guid RouteStopId { get; set; }
        public string? Platform { get; set; }
        public DateTime? PlatformChangedAtUtc { get; set; }

        public TrainRun TrainRun { get; set; } = null!;
        public RouteStop RouteStop { get; set; } = null!;
    }

}
