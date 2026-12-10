using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Network;

namespace EgyptRailways.Domain.Entities.Users;

public class CashierShift : Entity
{
    public Guid CashierUserId { get; set; }
    public Guid StationId { get; set; }
    public Guid TicketWindowId { get; set; }
    public DateTime OpenedAtUtc { get; set; } = DateTime.UtcNow;
    public DateTime? ClosedAtUtc { get; set; }
    public decimal OpeningCash { get; set; }
    public decimal? CountedCash { get; set; }
    public string? ClosingDifferenceNote { get; set; }

    public User Cashier { get; set; } = null!;
    public Station Station { get; set; } = null!;
    public TicketWindow TicketWindow { get; set; } = null!;
}
