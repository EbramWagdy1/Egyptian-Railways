using EgyptRailways.Application.DTOs.SupportDTOs;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Infrastructure.Data;
using EgyptRailways.Shared.Helpers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;

namespace EgyptRailways.Application.Services;

public sealed class SupportService
{
    private readonly AppDbContext _db;

    public SupportService(AppDbContext db)
    {
        _db = db;
    }

    public AppConfigDto GetAppConfig(IConfiguration configuration)
    {
        var minimum = configuration["App:MinSupportedVersion"]?.Trim();
        var maintenance = configuration.GetValue<bool>("App:Maintenance");
        var languages = configuration.GetSection("App:SupportedLanguages").Get<string[]>();
        return new AppConfigDto(
            string.IsNullOrWhiteSpace(minimum) ? "1.0.0" : minimum,
            languages is { Length: > 0 } ? languages : ["ar", "en"],
            maintenance);
    }

    public async Task<ComplaintDto> SubmitComplaintAsync(
        Guid userId,
        SubmitComplaintRequest request,
        CancellationToken cancellationToken)
    {
        if (!Enum.TryParse<ComplaintType>(request.Type, true, out var type))
            throw new TravelException(400, "InvalidComplaintType", "Type must be Complaint or Suggestion.");

        if (request.TicketId is Guid ticketId &&
            !await _db.Tickets.AsNoTracking().AnyAsync(ticket =>
                ticket.Id == ticketId && ticket.Booking.BookerUserId == userId,
                cancellationToken))
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");

        var complaint = new Complaint
        {
            UserId = userId,
            TicketId = request.TicketId,
            Type = type,
            Message = request.Message.Trim(),
            Status = ComplaintStatus.Submitted
        };
        await _db.Complaints.AddAsync(complaint, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        return ToComplaint(complaint);
    }

    public async Task<IReadOnlyList<ComplaintDto>> GetComplaintsAsync(
        Guid userId,
        CancellationToken cancellationToken)
    {
        var complaints = await _db.Complaints.AsNoTracking()
            .Where(complaint => complaint.UserId == userId)
            .OrderByDescending(complaint => complaint.CreatedAtUtc)
            .ToListAsync(cancellationToken);
        return complaints.Select(ToComplaint).ToList();
    }

    public async Task<SupportConversationDto> GetOrCreateChatAsync(
        Guid userId,
        CancellationToken cancellationToken)
    {
        var conversation = await _db.SupportConversations
            .Include(item => item.Messages)
            .Where(item => item.UserId == userId && item.Status != SupportStatus.Closed)
            .OrderByDescending(item => item.CreatedAtUtc)
            .FirstOrDefaultAsync(cancellationToken);
        if (conversation == null)
        {
            conversation = new SupportConversation
            {
                UserId = userId,
                Channel = SupportChannel.Chatbot,
                Status = SupportStatus.Open
            };
            await _db.SupportConversations.AddAsync(conversation, cancellationToken);
            await _db.SaveChangesAsync(cancellationToken);
        }
        return ToConversation(conversation);
    }

    public async Task<SupportConversationDto> SendChatMessageAsync(
        Guid userId,
        SendSupportMessageRequest request,
        CancellationToken cancellationToken)
    {
        var conversation = await _db.SupportConversations
            .Include(item => item.Messages)
            .Where(item => item.UserId == userId && item.Status != SupportStatus.Closed)
            .OrderByDescending(item => item.CreatedAtUtc)
            .FirstOrDefaultAsync(cancellationToken);
        if (conversation == null)
        {
            conversation = new SupportConversation
            {
                UserId = userId,
                Channel = SupportChannel.Chatbot,
                Status = SupportStatus.Open
            };
            await _db.SupportConversations.AddAsync(conversation, cancellationToken);
        }

        var message = new SupportMessage
        {
            ConversationId = conversation.Id,
            Sender = MessageSender.Passenger,
            SenderUserId = userId,
            Content = request.Content.Trim()
        };
        conversation.Messages.Add(message);
        await _db.SupportMessages.AddAsync(message, cancellationToken);
        var botReply = new SupportMessage
        {
            ConversationId = conversation.Id,
            Sender = MessageSender.Bot,
            Content = "تم استلام رسالتك. يمكن استمرار المحادثة هنا، وسيتم التحويل إلى موظف خدمة عملاء عند الحاجة."
        };
        conversation.Messages.Add(botReply);
        await _db.SupportMessages.AddAsync(botReply, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        return ToConversation(conversation);
    }

    private static ComplaintDto ToComplaint(Complaint complaint) =>
        new(
            complaint.Id,
            complaint.TicketId,
            complaint.Type.ToString(),
            complaint.Message,
            complaint.Status.ToString(),
            complaint.Response,
            new DateTimeOffset(DateTime.SpecifyKind(complaint.CreatedAtUtc, DateTimeKind.Utc)));

    private static SupportConversationDto ToConversation(SupportConversation conversation) =>
        new(
            conversation.Id,
            conversation.Channel.ToString(),
            conversation.Status.ToString(),
            conversation.Messages
                .OrderBy(message => message.CreatedAtUtc)
                .Select(message => new SupportMessageDto(
                    message.Id,
                    message.Sender.ToString(),
                    message.Content,
                    new DateTimeOffset(DateTime.SpecifyKind(message.CreatedAtUtc, DateTimeKind.Utc))))
                .ToList(),
            new DateTimeOffset(DateTime.SpecifyKind(conversation.CreatedAtUtc, DateTimeKind.Utc)));
}
