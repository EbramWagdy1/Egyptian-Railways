using EgyptRailways.Domain.Entities.Users;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Seeders;

public static class AdminSeed
{
    // Admin password: Admin@123
    private const string SeedPasswordHash =
        "AQAAAAIAAYagAAAAEP5aHwcG2l1GD7w8xUD5OlSH4IHL+o2c+W+LXEf9ipCDniAM4aEKY/KBoMYxquU9zg==";

    public static void Seed(ModelBuilder modelBuilder)
    {
        var adminId = Guid.Parse("b0000000-0000-0000-0000-000000000005");

        modelBuilder.Entity<User>().HasData(new User
        {
            Id = adminId,
            UserName = "ADMIN001",
            NormalizedUserName = "ADMIN001",
            Email = "admin@egyrail.gov.eg",
            NormalizedEmail = "ADMIN@EGYRAIL.GOV.EG",
            EmailConfirmed = true,
            PhoneNumber = "01000000005",
            PhoneNumberConfirmed = true,
            FullName = "إدارة سكك حديد مصر",
            PassengerType = PassengerType.Egyptian,
            Nationality = "EG",
            IsActive = true,
            SecurityStamp = "admin-seed-security-ADMIN001",
            ConcurrencyStamp = "admin-seed-concurrency-ADMIN001",
            PasswordHash = SeedPasswordHash
        });

        modelBuilder.Entity<IdentityUserRole<Guid>>().HasData(new IdentityUserRole<Guid>
        {
            UserId = adminId,
            RoleId = Guid.Parse("00000000-0000-0000-0000-000000001004")
        });
    }
}
