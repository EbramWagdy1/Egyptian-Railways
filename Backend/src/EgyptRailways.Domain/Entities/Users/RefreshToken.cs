using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Users
{
    /// <summary>Stores a refresh token issued to an authenticated Identity user.</summary>
    /// <remarks>Tracks creation, expiry, optional revocation, and the owning user.</remarks>
    public class RefreshToken : Entity
    {
        public string Token { get; set; } = string.Empty;
        public DateTime Expires { get; set; }
        public DateTime Created { get; set; } = DateTime.UtcNow;
        public DateTime? Revoked { get; set; }
        public Guid UserId { get; set; }
        public User User { get; set; } = null!;
    }
}
