using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class CarriageRepository : GenericRepository<Carriage>, ICarriageRepository
    {
        public CarriageRepository(AppDbContext context) : base(context) { }
    }
}
