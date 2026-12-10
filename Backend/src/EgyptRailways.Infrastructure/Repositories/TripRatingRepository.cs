using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class TripRatingRepository : GenericRepository<TripRating>, ITripRatingRepository
    {
        public TripRatingRepository(AppDbContext context) : base(context) { }
    }
}
