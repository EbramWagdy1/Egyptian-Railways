using EgyptRailways.Domain.Entities.Network;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Seeders;

public static class NetworkSeed
{
    private static readonly DateTime SeededAtUtc = new(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
    private static readonly TrainData[] Trains =
    [
        new(1, "901", "901"), // Cairo → Alexandria
        new(2, "916", "916"), // Alexandria → Cairo
        new(3, "980", "980"), // Cairo → Aswan
        new(4, "981", "981")  // Aswan → Cairo
    ];

    public static void Seed(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Station>().HasData(
            Station(1, "CAI", "القاهرة", "Cairo Station", "Cairo", "Cairo"),
            Station(2, "BSH", "محطة قطارات صعيد مصر بمنطقة بشتيل", "Upper Egypt Railway Station", "Bashteel", "Cairo"),
            Station(3, "ALX", "محطة الأسكندرية", "Alexandria Station", "Alexandria", "Delta"),
            Station(4, "PSD", "محطة بورسعيد", "Port Said Station", "Port Said", "Delta"),
            Station(5, "ISM", "محطة الإسماعيلية", "Ismailia Station", "Ismailia", "Delta"),
            Station(6, "ZAG", "محطة الزقازيق", "Zagazig Station", "Zagazig", "Delta"),
            Station(7, "SBG", "محطة سيدي جابر", "Sidi Gaber Railway Station", "Alexandria", "Delta"),
            Station(8, "SUE", "محطة السويس", "Suez Station", "Suez", "Delta"),
            Station(9, "DMH", "محطة دمنهور", "Damanhour Station", "Damanhour", "Delta"),
            Station(10, "FYM", "محطة الفيوم", "Fayoum Station", "Fayoum", "UpperEgypt"),
            Station(11, "QEN", "محطة قنا", "Qena Station", "Qena", "UpperEgypt"),
            Station(12, "BFS", "محطة بنى سويف", "Beni Suef Station", "Beni Suef", "UpperEgypt"),
            Station(13, "ASY", "محطة أسيوط", "Assiut Station", "Assiut", "UpperEgypt"),
            Station(14, "MNY", "محطة المنيا", "Minya Station", "Minya", "UpperEgypt"),
            Station(15, "SHG", "محطة سوهاج", "Sohag Station", "Sohag", "UpperEgypt"),
            Station(16, "SHB", "محطة شبين الكوم", "Shebin El-Kom Station", "Shebin El-Kom", "Delta"),
            Station(17, "BNH", "محطة بنها", "Banha Station", "Banha", "Delta"),
            Station(18, "TNT", "محطة طنطا", "Tanta Station", "Tanta", "Delta"),
            Station(19, "MAT", "محطة مرسى مطروح", "Marsa Matrouh Station", "Marsa Matrouh", "Delta"),
            Station(20, "ASW", "محطة أسوان", "Aswan Station", "Aswan", "UpperEgypt"),
            Station(21, "LXR", "محطة الأقصر", "Luxor Station", "Luxor", "UpperEgypt"),
            Station(22, "MNS", "محطة المنصورة", "Mansoura Station", "Mansoura", "Delta"));

        modelBuilder.Entity<Train>().HasData(Trains.Select(train => new Train
        {
            Id = TrainId(train.Id),
            CreatedAtUtc = SeededAtUtc,
            Number = train.Number,
            Name = train.Name,
            IsActive = true
        }).ToArray());
        modelBuilder.Entity<Carriage>().HasData(BuildCarriages());
        modelBuilder.Entity<Seat>().HasData(BuildSeats());
        modelBuilder.Entity<TicketWindow>().HasData(
            TicketWindow(1, 1), TicketWindow(1, 2), TicketWindow(1, 3),
            TicketWindow(3, 1), TicketWindow(3, 2),
            TicketWindow(20, 1), TicketWindow(20, 2));
    }

    public static Guid StationId(int id) =>
        Guid.Parse($"a1000000-0000-0000-0000-{id:D12}");

    public static Guid TicketWindowId(int stationId, int number) =>
        Guid.Parse($"a8000000-0000-0000-0000-{stationId * 100 + number:D12}");

    public static Guid TrainId(int id) =>
        Guid.Parse($"a5000000-0000-0000-0000-{id:D12}");

    private static Station Station(
        int id,
        string code,
        string nameAr,
        string nameEn,
        string city,
        string region)
    {
        return new Station
        {
            Id = StationId(id),
            CreatedAtUtc = SeededAtUtc,
            Code = code,
            NameAr = nameAr,
            NameEn = nameEn,
            City = city,
            Region = region,
            IsActive = true
        };
    }

    private static Carriage[] BuildCarriages()
    {
        return Trains
            .SelectMany(train => Enumerable.Range(1, 5).Select(number => new Carriage
            {
                Id = CarriageId(train.Id, number),
                CreatedAtUtc = SeededAtUtc,
                TrainId = TrainId(train.Id),
                Number = number,
                Class = train.Id <= 2
                    ? number <= 3 ? CarriageClass.AirConditioned : CarriageClass.Economy
                    : CarriageClass.Vip
            }))
            .ToArray();
    }

    private static Seat[] BuildSeats()
    {
        return Trains
            .SelectMany(train => Enumerable.Range(1, 5)
                .SelectMany(carriageNumber => Enumerable.Range(1, 48).Select(seatNumber => new Seat
                {
                    Id = SeatId(train.Id, carriageNumber, seatNumber),
                    CreatedAtUtc = SeededAtUtc,
                    CarriageId = CarriageId(train.Id, carriageNumber),
                    Number = seatNumber,
                    IsWindow = (seatNumber - 1) % 4 is 0 or 3
                })))
            .ToArray();
    }

    private static TicketWindow TicketWindow(int stationId, int number)
    {
        return new TicketWindow
        {
            Id = Guid.Parse($"a8000000-0000-0000-0000-{stationId * 100 + number:D12}"),
            CreatedAtUtc = SeededAtUtc,
            StationId = StationId(stationId),
            Number = number,
            IsActive = true
        };
    }

    public static Guid CarriageId(int trainId, int carriageNumber) =>
        Guid.Parse($"a6000000-0000-0000-0000-{trainId * 100 + carriageNumber:D12}");

    public static Guid SeatId(int trainId, int carriageNumber, int seatNumber) =>
        Guid.Parse($"a7000000-0000-0000-0000-{trainId * 10000 + carriageNumber * 100 + seatNumber:D12}");

    private sealed record TrainData(int Id, string Number, string Name);
}
