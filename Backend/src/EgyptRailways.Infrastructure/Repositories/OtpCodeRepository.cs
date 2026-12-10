using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class OtpCodeRepository : GenericRepository<OtpCode>, IOtpCodeRepository
    {
        public OtpCodeRepository(AppDbContext context) : base(context) { }
    }
}
