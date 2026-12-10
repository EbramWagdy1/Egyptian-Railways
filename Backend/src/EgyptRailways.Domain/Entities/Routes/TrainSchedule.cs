using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Defines a recurring train service on a route and weekdays.</summary>
    /// <remarks>Schedules are used to generate individual train runs for future travel dates.</remarks>
    public class TrainSchedule : Entity
    {
        public Guid TrainId { get; set; }
        public Guid RouteId { get; set; }
        public WeekDays DepartureDays { get; set; }
        public DateOnly ValidFrom { get; set; }
        public DateOnly? ValidTo { get; set; }
        public bool IsActive { get; set; } = true;

        public Train Train { get; set; } = null!;
        public Route Route { get; set; } = null!;
        public ICollection<TrainRun> Runs { get; set; } = new List<TrainRun>();
    }
}
