using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities
{
    /// <summary>Represents a passenger complaint or suggestion submitted to the railway.</summary>
    /// <remarks>May optionally reference a ticket and supports a review response and resolution status.</remarks>
    public class Complaint : Entity
    {
        public Guid UserId { get; set; }
        public Guid? TicketId { get; set; }
        public ComplaintType Type { get; set; }
        public string Message { get; set; } = string.Empty;
        public ComplaintStatus Status { get; set; } = ComplaintStatus.UnderReview;
        public string? Response { get; set; }

        public User User { get; set; } = null!;
    }
}
