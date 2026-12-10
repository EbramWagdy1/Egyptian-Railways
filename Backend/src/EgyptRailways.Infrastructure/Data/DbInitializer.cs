using EgyptRailways.Infrastructure.Seeders;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Data
{
    public class DbInitializer
    {
        private readonly ModelBuilder _modelBuilder;

        public DbInitializer(ModelBuilder modelBuilder)
        {
            _modelBuilder = modelBuilder;
        }

        public void Seed()
        {
            RoleSeed.Seed(_modelBuilder);
            NetworkSeed.Seed(_modelBuilder);
            RoutesSeed.Seed(_modelBuilder);
            RewardSeed.Seed(_modelBuilder);
            StaffSeed.Seed(_modelBuilder);
            AdminSeed.Seed(_modelBuilder);
        }
    }
}
