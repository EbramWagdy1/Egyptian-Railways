using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TrainRepository : GenericRepository<Train>, ITrainRepository
    {
        public TrainRepository(AppDbContext context) : base(context) { }
    }
}
