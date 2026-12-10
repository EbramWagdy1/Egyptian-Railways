using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Network
{
    /// <summary>Represents a physical seat in a carriage.</summary>
    /// <remarks>The seat number is unique within its carriage and participates in holds and ticket allocation.</remarks>
    public class Seat : Entity
    {
        public Guid CarriageId { get; set; }
        public int Number { get; set; }
        public bool IsWindow { get; set; }

        public Carriage Carriage { get; set; } = null!;
    }

}
