using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class FineRepository : GenericRepository<Fine>, IFineRepository
    {
        public FineRepository(AppDbContext context) : base(context) { }
    }
}
