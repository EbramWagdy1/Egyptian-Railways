using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TrainScheduleRepository : GenericRepository<TrainSchedule>, ITrainScheduleRepository
    {
        public TrainScheduleRepository(AppDbContext context) : base(context) { }
    }
}
