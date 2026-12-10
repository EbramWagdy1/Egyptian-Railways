using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class PointTransactionRepository : GenericRepository<PointTransaction>, IPointTransactionRepository
    {
        public PointTransactionRepository(AppDbContext context) : base(context) { }
    }
}
