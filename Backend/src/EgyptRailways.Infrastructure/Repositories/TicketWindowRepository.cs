using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TicketWindowRepository : GenericRepository<TicketWindow>, ITicketWindowRepository
    {
        public TicketWindowRepository(AppDbContext context) : base(context) { }
    }
}
