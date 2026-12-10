using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Users;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Seeders;

public static class StaffSeed
{
    // Staff Password Hash: "Staff@123"
    private const string SeedPasswordHash =
        "AQAAAAIAAYagAAAAEOcSLrp15cET/jQSwjE+JzjAXyvmF/Fb9/Qoc96Xg+f2Oo9lQvdJqAaYKBuhTGVi2Q==";

    public static void Seed(ModelBuilder modelBuilder)
    {
        var users = new[]
        {
            User(StaffUserId(1), "CASH001", "cashier1@egyrail.gov.eg",
                "أحمد محمود علي", "01000000001"),
            User(StaffUserId(2), "CASH002", "cashier2@egyrail.gov.eg",
                "مريم حسن إبراهيم", "01000000002"),
            User(StaffUserId(3), "COND001", "conductor1@egyrail.gov.eg",
                "محمد عبد الرحمن", "01000000003"),
            User(StaffUserId(4), "COND002", "conductor2@egyrail.gov.eg",
                "سارة خالد مصطفى", "01000000004")
        };

        modelBuilder.Entity<User>().HasData(users);

        modelBuilder.Entity<IdentityUserRole<Guid>>().HasData(
            UserRole(StaffUserId(1), UserRoleId(global::UserRole.Cashier)),
            UserRole(StaffUserId(2), UserRoleId(global::UserRole.Cashier)),
            UserRole(StaffUserId(3), UserRoleId(global::UserRole.Conductor)),
            UserRole(StaffUserId(4), UserRoleId(global::UserRole.Conductor)));

        modelBuilder.Entity<Staff>().HasData(
            StaffMember(StaffUserId(1), "CASH001", StaffRole.Cashier,
                NetworkSeed.StationId(1), NetworkSeed.TicketWindowId(1, 1)),
            StaffMember(StaffUserId(2), "CASH002", StaffRole.Cashier,
                NetworkSeed.StationId(3), NetworkSeed.TicketWindowId(3, 1)),
            StaffMember(StaffUserId(3), "COND001", StaffRole.Conductor,
                NetworkSeed.StationId(1), null),
            StaffMember(StaffUserId(4), "COND002", StaffRole.Conductor,
                NetworkSeed.StationId(20), null));
    }

    internal static Guid StaffUserId(int id) =>
        Guid.Parse($"b0000000-0000-0000-0000-{id:D12}");

    private static User User(Guid id, string employeeCode, string email, string fullName, string phoneNumber)
    {
        return new User
        {
            Id = id,
            UserName = employeeCode,
            NormalizedUserName = employeeCode,
            Email = email,
            NormalizedEmail = email.ToUpperInvariant(),
            EmailConfirmed = true,
            PhoneNumber = phoneNumber,
            PhoneNumberConfirmed = true,
            FullName = fullName,
            PassengerType = PassengerType.Egyptian,
            Nationality = "EG",
            IsActive = true,
            SecurityStamp = $"staff-seed-security-{employeeCode}",
            ConcurrencyStamp = $"staff-seed-concurrency-{employeeCode}",
            PasswordHash = SeedPasswordHash
        };
    }

    private static IdentityUserRole<Guid> UserRole(Guid userId, Guid roleId) =>
        new() { UserId = userId, RoleId = roleId };

    private static Guid UserRoleId(UserRole role) =>
        Guid.Parse($"00000000-0000-0000-0000-{1000 + (int)role:D12}");

    private static Staff StaffMember(
        Guid userId,
        string employeeCode,
        StaffRole role,
        Guid stationId,
        Guid? ticketWindowId)
    {
        return new Staff
        {
            UserId = userId,
            EmployeeCode = employeeCode,
            Role = role,
            HomeStationId = stationId,
            TicketWindowId = ticketWindowId,
            IsActive = true
        };
    }
}
