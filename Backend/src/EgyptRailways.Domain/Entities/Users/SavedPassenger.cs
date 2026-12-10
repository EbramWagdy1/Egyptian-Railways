using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Users
{
    /// <summary>Stores a passenger from a user's reusable address book.</summary>
    /// <remarks>Tickets keep their own passenger snapshot when booked and do not depend on later edits to saved passengers.</remarks>
    public class SavedPassenger : Entity
    {
        public Guid UserId { get; set; }
        public string FullName { get; set; } = string.Empty;
        public PassengerType PassengerType { get; set; } = PassengerType.Egyptian;
        public string? NationalId { get; set; }
        public string? Nationality { get; set; }
        public string? PassportNumber { get; set; }
        public Relationship Relationship { get; set; }

        public User User { get; set; } = null!;
    }

}
