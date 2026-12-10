using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Network
{
    /// <summary>Represents a staffed ticket counter window in a station.</summary>
    /// <remarks>The window number is unique within a station and may be assigned to a cashier.</remarks>
    public class TicketWindow : Entity
    {
        public Guid StationId { get; set; }
        public int Number { get; set; }
        public bool IsActive { get; set; } = true;

        public Station Station { get; set; } = null!;
    }

}
