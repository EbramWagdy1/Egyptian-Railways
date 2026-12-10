using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Seeders
{
    public static class RoleSeed
    {
        public static void Seed(ModelBuilder modelBuilder)
        {
            foreach (var role in Enum.GetValues<UserRole>())
            {
                modelBuilder.Entity<IdentityRole<Guid>>().HasData(new IdentityRole<Guid>
                {
                    Id = Guid.Parse($"00000000-0000-0000-0000-{1000 + (int)role:D12}"),
                    ConcurrencyStamp = role switch
                    {
                        UserRole.Passenger => "41ca4e37-9643-490a-a893-70e857fe3b10",
                        UserRole.Cashier => "e52f582a-57c5-4a07-99bb-93889257cb10",
                        UserRole.Conductor => "3610a31c-af55-4eda-a0e0-4bf18a45087b",
                        UserRole.Administrator => "c78c9109-4500-4836-82d7-982168d6fe2e",
                        _ => throw new ArgumentOutOfRangeException(nameof(role), role, "A seeded identity role is missing a concurrency stamp.")
                    },
                    Name = role.ToString(),
                    NormalizedName = role.ToString().ToUpper()
                });
            }
        }
    }
}
