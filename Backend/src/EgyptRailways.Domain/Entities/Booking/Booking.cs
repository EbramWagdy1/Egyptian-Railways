using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Groups tickets belonging to one purchase or counter sale.</summary>
    /// <remarks>Contains the public booking reference, channel, total amount, and collection of passenger tickets.</remarks>
    public class Booking : Entity
    {
        public string Reference { get; set; } = string.Empty;   // unique
        public Guid? BookerUserId { get; set; }                 // null = walk-in at a counter
        public Guid TrainRunId { get; set; }
        public BookingStatus Status { get; set; } = BookingStatus.Confirmed;
        public BookingChannel Channel { get; set; }
        public Guid? CreatedByStaffUserId { get; set; }
        public string? IdempotencyKey { get; set; }
        public string? IdempotencyRequestHash { get; set; }
        public string? TermsVersion { get; set; }
        public DateTime? TermsAcceptedAtUtc { get; set; }
        public decimal TotalAmount { get; set; }
        public DateTime? CancelledAtUtc { get; set; }
        public string? CancellationReasonText { get; set; }
        public string? CancellationComment { get; set; }

        public User? Booker { get; set; }
        public TrainRun TrainRun { get; set; } = null!;
        public ICollection<Ticket> Tickets { get; set; } = new List<Ticket>();
    }

}
