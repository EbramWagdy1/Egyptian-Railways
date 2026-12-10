using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class RefreshTokenRepository : GenericRepository<RefreshToken>, IRefreshTokenRepository
    {
        private readonly AppDbContext _context;

        public RefreshTokenRepository(AppDbContext context) : base(context)
        {
            _context = context;
        }

        public Task<RefreshToken?> GetActiveWithUserAsync(string token, DateTime utcNow)
        {
            return _context.RefreshTokens
                .Include(refreshToken => refreshToken.User)
                .FirstOrDefaultAsync(refreshToken =>
                    refreshToken.Token == token &&
                    refreshToken.Revoked == null &&
                    refreshToken.Expires > utcNow);
        }

        public async Task<IReadOnlyList<RefreshToken>> GetActiveByUserAsync(Guid userId, DateTime utcNow)
        {
            return await _context.RefreshTokens
                .Where(refreshToken =>
                    refreshToken.UserId == userId &&
                    refreshToken.Revoked == null &&
                    refreshToken.Expires > utcNow)
                .ToListAsync();
        }
    }
}
