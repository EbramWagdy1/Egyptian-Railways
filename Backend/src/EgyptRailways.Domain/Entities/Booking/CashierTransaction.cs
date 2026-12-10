using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Booking;

public enum CashierTransactionType
{
    Sale = 1,
    Activation = 2,
    Fine = 3,
    Cancellation = 4
}

public class CashierTransaction : Entity
{
    public Guid ShiftId { get; set; }
    public Guid CashierUserId { get; set; }
    public CashierTransactionType Type { get; set; }
    public string Reference { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Status { get; set; } = "Completed";
    public Guid? BookingId { get; set; }
    public Guid? TicketId { get; set; }
    public string? IdempotencyKey { get; set; }
    public string? IdempotencyRequestHash { get; set; }
    public string? PassengerName { get; set; }

    public CashierShift Shift { get; set; } = null!;
    public User Cashier { get; set; } = null!;
}
