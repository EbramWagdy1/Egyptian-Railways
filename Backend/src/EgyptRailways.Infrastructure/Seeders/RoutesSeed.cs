using EgyptRailways.Domain.Entities.Routes;
using Microsoft.EntityFrameworkCore;
using System.Globalization;

namespace EgyptRailways.Infrastructure.Seeders;

public static class RoutesSeed
{
    private static readonly DateTime SeededAtUtc = new(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
    private static readonly DateOnly EffectiveFrom = new(2026, 1, 1);
    private const WeekDays Daily = WeekDays.Sunday | WeekDays.Monday | WeekDays.Tuesday |
        WeekDays.Wednesday | WeekDays.Thursday | WeekDays.Friday | WeekDays.Saturday;

    public static void Seed(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Route>().HasData(
            Route(1, "CAI-ALX", "القاهرة - الإسكندرية", "Cairo - Alexandria"),
            Route(2, "ALX-CAI", "الإسكندرية - القاهرة", "Alexandria - Cairo"),
            Route(3, "CAI-ASW", "القاهرة - أسوان", "Cairo - Aswan"),
            Route(4, "ASW-CAI", "أسوان - القاهرة", "Aswan - Cairo"));

        modelBuilder.Entity<RouteStop>().HasData(
            Stop(1, 1, 1, 1, null, "07:00", 0m),
            Stop(2, 1, 17, 2, "07:43", "07:45", 45m),
            Stop(3, 1, 18, 3, "08:22", "08:25", 44m),
            Stop(4, 1, 9, 4, "09:15", "09:18", 64m),
            Stop(5, 1, 7, 5, "10:10", "10:12", 60m),
            Stop(6, 1, 3, 6, "10:20", null, 5m),
            Stop(7, 2, 3, 1, null, "16:00", 0m),
            Stop(8, 2, 7, 2, "16:08", "16:10", 5m),
            Stop(9, 2, 9, 3, "16:58", "17:01", 60m),
            Stop(10, 2, 18, 4, "17:50", "17:53", 64m),
            Stop(11, 2, 17, 5, "18:30", "18:32", 44m),
            Stop(12, 2, 1, 6, "19:20", null, 45m),
            Stop(13, 3, 1, 1, null, "14:50", 0m),
            Stop(14, 3, 12, 2, "17:25", "17:28", 120m),
            Stop(15, 3, 14, 3, "19:30", "19:35", 135m),
            Stop(16, 3, 13, 4, "22:15", "22:20", 130m),
            Stop(17, 3, 15, 5, "01:00", "01:05", 120m, 1),
            Stop(18, 3, 11, 6, "03:00", "03:05", 90m, 1),
            Stop(19, 3, 21, 7, "06:00", "06:05", 65m, 1),
            Stop(20, 3, 20, 8, "09:30", null, 220m, 1),
            Stop(21, 4, 20, 1, null, "08:00", 0m),
            Stop(22, 4, 21, 2, "11:00", "11:05", 220m),
            Stop(23, 4, 11, 3, "12:20", "12:25", 65m),
            Stop(24, 4, 15, 4, "14:20", "14:25", 90m),
            Stop(25, 4, 13, 5, "16:00", "16:05", 120m),
            Stop(26, 4, 14, 6, "18:05", "18:10", 130m),
            Stop(27, 4, 12, 7, "20:00", "20:05", 135m),
            Stop(28, 4, 1, 8, "22:00", null, 120m));

        modelBuilder.Entity<TrainSchedule>().HasData(
            Schedule(1, 1, 1),
            Schedule(2, 2, 2),
            Schedule(3, 3, 3),
            Schedule(4, 4, 4));
        modelBuilder.Entity<FareRule>().HasData(BuildFareRules());
    }

    private static Route Route(int id, string code, string nameAr, string nameEn)
    {
        return new Route
        {
            Id = Guid.Parse($"a2000000-0000-0000-0000-{id:D12}"),
            CreatedAtUtc = SeededAtUtc,
            Code = code,
            NameAr = nameAr,
            NameEn = nameEn,
            IsActive = true
        };
    }

    private static RouteStop Stop(
        int id,
        int routeId,
        int stationId,
        int sequence,
        string? arrivalTime,
        string? departureTime,
        decimal distanceFromPreviousKm,
        int dayOffset = 0)
    {
        return new RouteStop
        {
            Id = Guid.Parse($"a3000000-0000-0000-0000-{id:D12}"),
            CreatedAtUtc = SeededAtUtc,
            RouteId = Guid.Parse($"a2000000-0000-0000-0000-{routeId:D12}"),
            StationId = NetworkSeed.StationId(stationId),
            Sequence = sequence,
            ArrivalTime = ParseTime(arrivalTime),
            DepartureTime = ParseTime(departureTime),
            ArrivalDayOffset = dayOffset,
            DepartureDayOffset = dayOffset,
            DistanceFromPreviousKm = distanceFromPreviousKm
        };
    }

    private static TrainSchedule Schedule(int id, int trainId, int routeId)
    {
        return new TrainSchedule
        {
            Id = Guid.Parse($"a9000000-0000-0000-0000-{id:D12}"),
            CreatedAtUtc = SeededAtUtc,
            TrainId = NetworkSeed.TrainId(trainId),
            RouteId = Guid.Parse($"a2000000-0000-0000-0000-{routeId:D12}"),
            DepartureDays = Daily,
            ValidFrom = EffectiveFrom,
            IsActive = true
        };
    }

    private static FareRule[] BuildFareRules()
    {
        var routes = new[]
        {
            new[] { 1, 17, 18, 9, 7, 3 },
            new[] { 3, 7, 9, 18, 17, 1 },
            new[] { 1, 12, 14, 13, 15, 11, 21, 20 },
            new[] { 20, 21, 11, 15, 13, 14, 12, 1 }
        };
        var ratesPerSegment = new[]
        {
            (CarriageClass.Economy, 20m),
            (CarriageClass.AirConditioned, 35m),
            (CarriageClass.Vip, 60m)
        };
        var rules = new List<FareRule>();
        var id = 1;

        foreach (var stationIds in routes)
        {
            for (var from = 0; from < stationIds.Length - 1; from++)
            {
                for (var to = from + 1; to < stationIds.Length; to++)
                {
                    foreach (var (carriageClass, rate) in ratesPerSegment)
                    {
                        foreach (var (category, multiplier) in new[]
                        {
                            (TicketCategory.Standard, 1m),
                            (TicketCategory.Discounted, 0.8m)
                        })
                        {
                            rules.Add(new FareRule
                            {
                                Id = Guid.Parse($"a4000000-0000-0000-0000-{id++:D12}"),
                                CreatedAtUtc = SeededAtUtc,
                                FromStationId = NetworkSeed.StationId(stationIds[from]),
                                ToStationId = NetworkSeed.StationId(stationIds[to]),
                                Class = carriageClass,
                                Category = category,
                                Price = decimal.Round((to - from) * rate * multiplier, 2),
                                EffectiveFrom = EffectiveFrom,
                                IsActive = true
                            });
                        }
                    }
                }
            }
        }

        return rules.ToArray();
    }

    private static TimeOnly? ParseTime(string? value) =>
        value == null ? null : TimeOnly.ParseExact(value, "HH:mm", CultureInfo.InvariantCulture);
}
