using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Defines a fare for a station pair, carriage class, and passenger category.</summary>
    /// <remarks>Fare rules are used to calculate booking prices for a route segment.</remarks>
    public class FareRule : Entity
    {
        public Guid FromStationId { get; set; }
        public Guid ToStationId { get; set; }
        public CarriageClass Class { get; set; }
        public TicketCategory Category { get; set; }
        public decimal Price { get; set; }                 // EGP
        public DateOnly EffectiveFrom { get; set; }
        public bool IsActive { get; set; } = true;
    }

}
