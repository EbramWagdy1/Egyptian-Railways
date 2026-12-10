using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class RewardRedemptionRepository : GenericRepository<RewardRedemption>, IRewardRedemptionRepository
    {
        public RewardRedemptionRepository(AppDbContext context) : base(context) { }
    }
}
