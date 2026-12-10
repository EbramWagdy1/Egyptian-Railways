using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Booking;

namespace EgyptRailways.Domain.Entities
{
    /// <summary>Stores one passenger rating for a completed ticket.</summary>
    /// <remarks>Each ticket may have a single rating containing a star score, tags, and optional comment.</remarks>
    public class TripRating : Entity
    {
        public Guid TicketId { get; set; }
        public Guid UserId { get; set; }
        public byte Stars { get; set; }                         // 1..5 (CHECK constraint)
        public RatingTags Tags { get; set; }
        public string? Comment { get; set; }

        public Ticket Ticket { get; set; } = null!;
    }
}
