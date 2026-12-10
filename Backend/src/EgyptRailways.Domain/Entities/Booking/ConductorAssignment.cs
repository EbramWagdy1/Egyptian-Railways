using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Assigns a conductor to a carriage for a specific train run.</summary>
    /// <remarks>The assignment is unique per train run and carriage pair.</remarks>
    public class ConductorAssignment : Entity
    {
        public Guid TrainRunId { get; set; }
        public Guid CarriageId { get; set; }
        public Guid StaffUserId { get; set; }

        public TrainRun TrainRun { get; set; } = null!;
        public Carriage Carriage { get; set; } = null!;
    }

}
