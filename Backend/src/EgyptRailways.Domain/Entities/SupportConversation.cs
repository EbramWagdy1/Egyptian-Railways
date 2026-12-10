using EgyptRailways.Domain.Common;
using EgyptRailways.Domain.Entities.Users;
using System;
using System.Collections.Generic;
using System.Text;

namespace EgyptRailways.Domain.Entities
{
    /// <summary>Represents a chatbot or live-agent support conversation.</summary>
    /// <remarks>Tracks assignment to an agent, conversation status, and the ordered support messages.</remarks>
    public class SupportConversation : Entity
    {
        public Guid UserId { get; set; }
        public SupportChannel Channel { get; set; }
        public SupportStatus Status { get; set; } = SupportStatus.Open;
        public Guid? AssignedAgentUserId { get; set; }

        public User User { get; set; } = null!;
        public ICollection<SupportMessage> Messages { get; set; } = new List<SupportMessage>();
    }

}
