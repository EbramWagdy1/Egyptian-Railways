using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Users;
using System;
using System.Collections.Generic;
using System.Text;

namespace EgyptRailways.Domain.Entities
{
    /// <summary>Stores notification history for a passenger or staff user.</summary>
    /// <remarks>Notifications may also be delivered in real time over SignalR and can reference a ticket or train run.</remarks>
    public class Notification : Entity
    {
        public Guid UserId { get; set; }
        public NotificationType Type { get; set; }
        public string TitleAr { get; set; } = string.Empty;
        public string TitleEn { get; set; } = string.Empty;
        public string BodyAr { get; set; } = string.Empty;
        public string BodyEn { get; set; } = string.Empty;
        public Guid? TicketId { get; set; }
        public Guid? TrainRunId { get; set; }
        public bool IsRead { get; set; }

        public User User { get; set; } = null!;
    }

}
