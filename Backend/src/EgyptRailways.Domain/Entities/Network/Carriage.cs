using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Network
{
    /// <summary>Represents a numbered carriage belonging to a train.</summary>
    /// <remarks>The carriage number is unique within a train and its class determines layout and fare classification.</remarks>
    public class Carriage : Entity
    {
        public Guid TrainId { get; set; }
        public int Number { get; set; }
        public CarriageClass Class { get; set; }

        public Train Train { get; set; } = null!;
        public ICollection<Seat> Seats { get; set; } = new List<Seat>();
    }

}
