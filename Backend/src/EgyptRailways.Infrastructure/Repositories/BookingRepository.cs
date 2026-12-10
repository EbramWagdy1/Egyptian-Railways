using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class BookingRepository : GenericRepository<BookingEntity>, IBookingRepository
    {
        public BookingRepository(AppDbContext context) : base(context) { }
    }
}
