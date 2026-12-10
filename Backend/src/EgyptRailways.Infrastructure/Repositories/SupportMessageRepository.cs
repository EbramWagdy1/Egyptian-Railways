using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class SupportMessageRepository : GenericRepository<SupportMessage>, ISupportMessageRepository
    {
        public SupportMessageRepository(AppDbContext context) : base(context) { }
    }
}
