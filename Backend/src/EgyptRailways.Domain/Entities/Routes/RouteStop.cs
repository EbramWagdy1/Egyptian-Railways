using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Represents an ordered station stop in a route.</summary>
    /// <remarks>Contains fixed arrival/departure timing and is unique by route sequence and station.</remarks>
    public class RouteStop : Entity
    {
        public Guid RouteId { get; set; }
        public Guid StationId { get; set; }
        public int Sequence { get; set; }                  // 1 = origin

        // Null at origin (no arrival) and at terminus (no departure)
        public TimeOnly? ArrivalTime { get; set; }
        public TimeOnly? DepartureTime { get; set; }

        // Days after the run's origin date (VIP 1005: leaves 14:50, arrives 09:30 next day -> ArrivalDayOffset = 1)
        public int ArrivalDayOffset { get; set; }
        public int DepartureDayOffset { get; set; }
        public decimal DistanceFromPreviousKm { get; set; }

        public string? DefaultPlatform { get; set; }

        public Route Route { get; set; } = null!;
        public Station Station { get; set; } = null!;
    }

}
