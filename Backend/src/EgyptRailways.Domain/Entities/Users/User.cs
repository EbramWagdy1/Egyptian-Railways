using EgyptRailways.Domain.Entities.Loyalty;
using Microsoft.AspNetCore.Identity;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Domain.Entities.Users
{
    /// <summary>Represents an authenticated passenger or staff account.</summary>
    /// <remarks>Phone numbers and password/lockout behavior are managed by ASP.NET Core Identity. National identity or passport fields distinguish Egyptian and foreign passengers.</remarks>
    public class User : IdentityUser<Guid>
    {
        public string FullName { get; set; } = string.Empty;
        public PassengerType PassengerType { get; set; } = PassengerType.Egyptian;
        public string? NationalId { get; set; }      // 14 digits, Egyptians. Unique (filtered: NotNull)
        public string? PassportNumber { get; set; }  // Foreigners
        public string? Nationality { get; set; }     // ISO 3166-1 alpha-2, e.g. "EG"
        public string? ReferralCode { get; set; }
        public Guid? ReferredByUserId { get; set; }
        public bool IsActive { get; set; } = true;

        public LoyaltyAccount? Loyalty { get; set; }
        public Staff? Staff { get; set; }
        public ICollection<SavedPassenger> SavedPassengers { get; set; } = new List<SavedPassenger>();
        public ICollection<BookingEntity> Bookings { get; set; } = new List<BookingEntity>();
        public ICollection<Notification> Notifications { get; set; } = new List<Notification>();
        public ICollection<Complaint> Complaints { get; set; } = new List<Complaint>();
        public ICollection<SupportConversation> SupportConversations { get; set; } = new List<SupportConversation>();
    }
}
