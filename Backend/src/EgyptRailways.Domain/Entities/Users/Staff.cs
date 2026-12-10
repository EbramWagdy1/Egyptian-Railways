using EgyptRailways.Domain.Entities.Network;

namespace EgyptRailways.Domain.Entities.Users
{
    /// <summary>Contains cashier or conductor employee profile data.</summary>
    /// <remarks>The profile has a one-to-one relationship with the application user and supports station and ticket-window assignments.</remarks>
    public class Staff
    {
        public Guid UserId { get; set; }
        public string EmployeeCode { get; set; } = string.Empty;   // "EMP-20418", unique
        public StaffRole Role { get; set; }
        public Guid HomeStationId { get; set; }
        public Guid? TicketWindowId { get; set; }                  // cashiers only
        public bool IsActive { get; set; } = true;

        public User User { get; set; } = null!;
        public Station HomeStation { get; set; } = null!;
        public TicketWindow? TicketWindow { get; set; }
    }
}
