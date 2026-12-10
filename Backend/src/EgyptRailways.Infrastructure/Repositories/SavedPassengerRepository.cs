using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class SavedPassengerRepository : GenericRepository<SavedPassenger>, ISavedPassengerRepository
    {
        public SavedPassengerRepository(AppDbContext context) : base(context) { }
    }
}
