using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class ConductorAssignmentRepository : GenericRepository<ConductorAssignment>, IConductorAssignmentRepository
    {
        public ConductorAssignmentRepository(AppDbContext context) : base(context) { }
    }
}
