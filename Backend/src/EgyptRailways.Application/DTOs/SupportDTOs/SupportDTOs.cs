using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.SupportDTOs;

public sealed record AppConfigDto(
    string MinSupportedVersion,
    IReadOnlyList<string> SupportedLanguages,
    bool Maintenance);

public sealed record SubmitComplaintRequest
{
    public Guid? TicketId { get; init; }

    [Required]
    public string Type { get; init; } = "Complaint";

    [Required, StringLength(2000, MinimumLength = 2)]
    public required string Message { get; init; }
}

public sealed record ComplaintDto(
    Guid Id,
    Guid? TicketId,
    string Type,
    string Message,
    string Status,
    string? Response,
    DateTimeOffset CreatedAt);

public sealed record SupportConversationDto(
    Guid Id,
    string Channel,
    string Status,
    IReadOnlyList<SupportMessageDto> Messages,
    DateTimeOffset CreatedAt);

public sealed record SupportMessageDto(
    Guid Id,
    string Sender,
    string Content,
    DateTimeOffset CreatedAt);

public sealed record SendSupportMessageRequest
{
    [Required, StringLength(4000, MinimumLength = 1)]
    public required string Content { get; init; }
}
