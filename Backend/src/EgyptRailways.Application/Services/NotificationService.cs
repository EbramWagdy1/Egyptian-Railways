using AutoMapper;
using AutoMapper.QueryableExtensions;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Infrastructure.Data;
using EgyptRailways.Shared.Helpers;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public sealed class NotificationService
{
    private static readonly NotificationType[] TripNotificationTypes =
    [
        NotificationType.BookingConfirmed,
        NotificationType.ActivationReminder,
        NotificationType.TripReminder,
        NotificationType.TicketAutoCancelled,
        NotificationType.PlatformChanged,
        NotificationType.TripCancelled,
        NotificationType.SeatAvailable
    ];

    private readonly AppDbContext _db;
    private readonly IMapper _mapper;

    public NotificationService(AppDbContext db, IMapper mapper)
    {
        _db = db;
        _mapper = mapper;
    }

    public async Task<PageDto<NotificationDto>> GetNotificationsAsync(
        Guid userId,
        string? category,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default)
    {
        var normalizedCategory = string.IsNullOrWhiteSpace(category)
            ? "all"
            : category.Trim().ToLowerInvariant();
        if (normalizedCategory is not ("all" or "trips"))
            throw new TravelException(400, "InvalidCategory", "Category must be 'all' or 'trips'.");

        if (page < 1 || pageSize < 1 || pageSize > 100 ||
            (long)(page - 1) * pageSize > int.MaxValue)
        {
            throw new TravelException(
                400,
                "InvalidPagination",
                "Page must be positive and pageSize must be between 1 and 100.");
        }

        var query = _db.Notifications.AsNoTracking()
            .Where(notification => notification.UserId == userId);
        if (normalizedCategory == "trips")
            query = query.Where(notification => TripNotificationTypes.Contains(notification.Type));

        var totalCount = await query.CountAsync(cancellationToken);
        var items = await query
            .OrderByDescending(notification => notification.CreatedAtUtc)
            .ThenByDescending(notification => notification.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ProjectTo<NotificationDto>(_mapper.ConfigurationProvider)
            .ToListAsync(cancellationToken);

        return new PageDto<NotificationDto>(items, page, pageSize, totalCount);
    }

    public async Task MarkAsReadAsync(Guid userId, Guid notificationId, CancellationToken cancellationToken = default)
    {
        var notification = await _db.Notifications
            .SingleOrDefaultAsync(
                item => item.Id == notificationId && item.UserId == userId,
                cancellationToken);
        if (notification == null)
            throw new TravelException(404, "NotificationNotFound", "Notification not found.");

        if (notification.IsRead)
            return;

        notification.IsRead = true;
        await _db.SaveChangesAsync(cancellationToken);
    }

    public async Task MarkAllAsReadAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        await _db.Notifications
            .Where(notification => notification.UserId == userId && !notification.IsRead)
            .ExecuteUpdateAsync(
                updates => updates.SetProperty(notification => notification.IsRead, true),
                cancellationToken);
    }
}
