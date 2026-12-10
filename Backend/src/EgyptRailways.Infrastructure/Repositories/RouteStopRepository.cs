using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class RouteStopRepository : GenericRepository<RouteStop>, IRouteStopRepository
    {
        public RouteStopRepository(AppDbContext context) : base(context) { }
    }
}
