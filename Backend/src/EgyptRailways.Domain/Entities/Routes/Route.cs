using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Represents a direction-specific railway route.</summary>
    /// <remarks>A route contains ordered stops and is used by recurring train schedules.</remarks>
    public class Route : Entity
    {
        public string Code { get; set; } = string.Empty;
        public string NameAr { get; set; } = string.Empty;
        public string NameEn { get; set; } = string.Empty;
        public bool IsActive { get; set; } = true;

        public ICollection<RouteStop> Stops { get; set; } = new List<RouteStop>();
        public ICollection<TrainSchedule> Schedules { get; set; } = new List<TrainSchedule>();
    }
}
