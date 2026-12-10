using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TrainRunRepository : GenericRepository<TrainRun>, ITrainRunRepository
    {
        public TrainRunRepository(AppDbContext context) : base(context) { }
    }
}
