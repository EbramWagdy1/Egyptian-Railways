using EgyptRailways.Domain.Common;
using System;
using System.Collections.Generic;
using System.Text;

namespace EgyptRailways.Domain.Entities
{
    /// <summary>Represents a message within a passenger support conversation.</summary>
    /// <remarks>Records whether the passenger, chatbot, or live agent sent the message and when it was created.</remarks>
    public class SupportMessage : Entity
    {
        public Guid ConversationId { get; set; }
        public MessageSender Sender { get; set; }
        public Guid? SenderUserId { get; set; }
        public string Content { get; set; } = string.Empty;

        public SupportConversation Conversation { get; set; } = null!;
    }
}
