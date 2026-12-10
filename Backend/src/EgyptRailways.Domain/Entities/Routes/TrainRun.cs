using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Booking;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Domain.Entities.Routes
{
    /// <summary>Represents one actual trip instance on a specific travel date.</summary>
    /// <remarks>Runs are generated from train schedules and track status, stops, conductor assignments, bookings, and seat holds.</remarks>
    public class TrainRun : Entity
    {
        public Guid TrainScheduleId { get; set; }
        public DateOnly TravelDate { get; set; }
        public TrainRunStatus Status { get; set; } = TrainRunStatus.Scheduled;
        public string? CancellationReason { get; set; }

        public TrainSchedule TrainSchedule { get; set; } = null!;
        public ICollection<TrainRunStop> Stops { get; set; } = new List<TrainRunStop>();
        public ICollection<ConductorAssignment> ConductorAssignments { get; set; } = new List<ConductorAssignment>();
        public ICollection<BookingEntity> Bookings { get; set; } = new List<BookingEntity>();
        public ICollection<Ticket> Tickets { get; set; } = new List<Ticket>();
        public ICollection<SeatHold> SeatHolds { get; set; } = new List<SeatHold>();
    }

}
