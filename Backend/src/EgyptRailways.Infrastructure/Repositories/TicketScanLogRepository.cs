using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TicketScanLogRepository : GenericRepository<TicketScanLog>, ITicketScanLogRepository
    {
        public TicketScanLogRepository(AppDbContext context) : base(context) { }
    }
}
