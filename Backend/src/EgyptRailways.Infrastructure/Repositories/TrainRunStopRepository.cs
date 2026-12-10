using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TrainRunStopRepository : GenericRepository<TrainRunStop>, ITrainRunStopRepository
    {
        public TrainRunStopRepository(AppDbContext context) : base(context) { }
    }
}
