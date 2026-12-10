using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Represents a fine for an unactivated or otherwise invalid ticket.</summary>
    /// <remarks>The standard amount is one eighth of the ticket price and may be carried to a later booking until settled.</remarks>
    public class Fine : Entity
    {
        public Guid TicketId { get; set; }
        public Guid UserId { get; set; }
        public decimal Amount { get; set; }
        public FineReason Reason { get; set; }
        public bool IsSettled { get; set; }
        public DateTime? SettledAtUtc { get; set; }
        public Guid? SettledByStaffUserId { get; set; }         // cashier who collected it

        public Ticket Ticket { get; set; } = null!;
        public User User { get; set; } = null!;
    }
}
