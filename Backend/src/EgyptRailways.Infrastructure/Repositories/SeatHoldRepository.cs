using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class SeatHoldRepository : GenericRepository<SeatHold>, ISeatHoldRepository
    {
        public SeatHoldRepository(AppDbContext context) : base(context) { }
    }
}
