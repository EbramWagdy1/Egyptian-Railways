using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Users
{
    /// <summary>Represents a hashed one-time password sent to a phone number.</summary>
    /// <remarks>Stores purpose and expiry information while retaining only the hashed OTP value.</remarks>
    public class OtpCode : Entity
    {
        public Guid? UserId { get; set; }
        public string Destination { get; set; } = string.Empty;   // phone or email
        public OtpPurpose Purpose { get; set; }
        public string CodeHash { get; set; } = string.Empty;
        public DateTime ExpiresAtUtc { get; set; }
        public int Attempts { get; set; }
        public DateTime? ConsumedAtUtc { get; set; }
    }
}
