using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Represents one passenger seat for one route segment in a booking.</summary>
    /// <remarks>Tickets contain an immutable passenger snapshot, unique QR token, activation data, and scan audit information.</remarks>
    public class Ticket : Entity
    {
        public Guid BookingId { get; set; }
        public Guid TrainRunId { get; set; }                    // denormalized for the seat index
        public Guid SeatId { get; set; }
        public Guid FromRouteStopId { get; set; }
        public Guid ToRouteStopId { get; set; }
        public Guid? SavedPassengerId { get; set; }

        // Passenger snapshot at booking time
        public string PassengerFullName { get; set; } = string.Empty;
        public PassengerType PassengerType { get; set; }
        public string? PassengerNationalId { get; set; }
        public string? PassengerPassportNumber { get; set; }
        public string PassengerNationality { get; set; } = "EG";

        public TicketCategory Category { get; set; }
        public decimal Price { get; set; }
        public TicketStatus Status { get; set; } = TicketStatus.PendingActivation;

        public string QrToken { get; set; } = string.Empty;     // random, unique

        public DateTime? ActivatedAtUtc { get; set; }
        public Guid? ActivatedByStaffUserId { get; set; }
        public Guid? ActivationStationId { get; set; }
        public Guid? ActivationWindowId { get; set; }

        public DateTime? CancelledAtUtc { get; set; }
        public CancellationReason? CancellationReason { get; set; }
        public DateTime? UsedAtUtc { get; set; }                // boarded / trip completed

        [System.ComponentModel.DataAnnotations.Timestamp]       // use xmin on PostgreSQL
        public byte[] RowVersion { get; set; } = [];

        public Booking Booking { get; set; } = null!;
        public TrainRun TrainRun { get; set; } = null!;
        public Seat Seat { get; set; } = null!;
        public RouteStop FromStop { get; set; } = null!;
        public RouteStop ToStop { get; set; } = null!;
        public SavedPassenger? SavedPassenger { get; set; }
        public TripRating? Rating { get; set; }
        public ICollection<Fine> Fines { get; set; } = new List<Fine>();
        public ICollection<TicketScanLog> ScanLogs { get; set; } = new List<TicketScanLog>();
    }

}
