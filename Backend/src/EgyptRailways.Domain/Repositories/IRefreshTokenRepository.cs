using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Repositories
{
    public interface IRefreshTokenRepository : IGenericRepository<RefreshToken>
    {
        Task<RefreshToken?> GetActiveWithUserAsync(string token, DateTime utcNow);
        Task<IReadOnlyList<RefreshToken>> GetActiveByUserAsync(Guid userId, DateTime utcNow);
    }
}
