using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Routes;

namespace EgyptRailways.Domain.Entities.Network
{
    /// <summary>Represents a railway train asset and its carriage composition.</summary>
    /// <remarks>Schedules reference trains and the active fleet state determines whether a train can be assigned to a run.</remarks>
    public class Train : Entity
    {
        public string Number { get; set; } = string.Empty;   // "971", "1005", unique
        public string Name { get; set; } = string.Empty;     // "تحيا مصر"
        public bool IsActive { get; set; } = true;

        public ICollection<Carriage> Carriages { get; set; } = new List<Carriage>();
        public ICollection<TrainSchedule> Schedules { get; set; } = new List<TrainSchedule>();
    }
}
