using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Routes;

namespace EgyptRailways.Domain.Entities.Network
{
    /// <summary>Represents a physical railway station.</summary>
    /// <remarks>Stations are linked to routes, ticket windows, and staff assignments.</remarks>
    public class Station : Entity
    {
        public string Code { get; set; } = string.Empty;     // "ASW", "CAI", unique
        public string NameAr { get; set; } = string.Empty;
        public string NameEn { get; set; } = string.Empty;
        public string City { get; set; } = string.Empty;
        public string Region { get; set; } = "Cairo";
        public bool IsActive { get; set; } = true;

        public ICollection<TicketWindow> TicketWindows { get; set; } = new List<TicketWindow>();
        public ICollection<RouteStop> RouteStops { get; set; } = new List<RouteStop>();
    }

}
