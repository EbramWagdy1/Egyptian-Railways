using EgyptRailways.Domain.Entities.Loyalty;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Seeders;

public static class RewardSeed
{
    private static readonly DateTime SeededAtUtc = new(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);

    public static void Seed(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Reward>().HasData(
            new Reward
            {
                Id = Guid.Parse("a0000000-0000-0000-0000-000000000001"),
                CreatedAtUtc = SeededAtUtc,
                Code = "SEAT_PRIORITY",
                TitleAr = "أولوية اختيار المقعد",
                TitleEn = "Seat selection priority",
                Type = RewardType.SeatSelection,
                PointsCost = 300,
                ValidForDays = 1,
                IsActive = true
            },
            new Reward
            {
                Id = Guid.Parse("a0000000-0000-0000-0000-000000000002"),
                CreatedAtUtc = SeededAtUtc,
                Code = "EARLY_BOOKING_24H",
                TitleAr = "الحجز المبكر لمدة 24 ساعة",
                TitleEn = "Early booking for 24 hours",
                Type = RewardType.EarlyBooking,
                PointsCost = 500,
                ValidForDays = 1,
                IsActive = true
            });
    }
}
