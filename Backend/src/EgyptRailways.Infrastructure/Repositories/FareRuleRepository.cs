using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class FareRuleRepository : GenericRepository<FareRule>, IFareRuleRepository
    {
        public FareRuleRepository(AppDbContext context) : base(context) { }
    }
}
