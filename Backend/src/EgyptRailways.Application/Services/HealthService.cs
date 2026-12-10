using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Application.Services;

public sealed class HealthService
{
    private readonly AppDbContext _db;

    public HealthService(AppDbContext db)
    {
        _db = db;
    }

    public Task<bool> IsHealthyAsync(CancellationToken cancellationToken = default)
    {
        return _db.Database.CanConnectAsync(cancellationToken);
    }
}
