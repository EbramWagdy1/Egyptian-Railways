using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Entities.Booking;

public sealed class SeatAlert : Entity
{
    public Guid UserId { get; set; }
    public Guid TrainRunId { get; set; }

    public User User { get; set; } = null!;
    public TrainRun TrainRun { get; set; } = null!;
}
