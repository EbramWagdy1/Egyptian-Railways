using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class SupportConversationRepository : GenericRepository<SupportConversation>, ISupportConversationRepository
    {
        public SupportConversationRepository(AppDbContext context) : base(context) { }
    }
}
