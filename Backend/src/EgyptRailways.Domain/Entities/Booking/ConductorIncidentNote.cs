using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Booking;

/// <summary>Records a conductor's incident note for a train run and optional ticket.</summary>
public class ConductorIncidentNote : Entity
{
    public Guid StaffUserId { get; set; }
    public Guid TrainRunId { get; set; }
    public Guid? TicketId { get; set; }
    public string Text { get; set; } = string.Empty;
}
