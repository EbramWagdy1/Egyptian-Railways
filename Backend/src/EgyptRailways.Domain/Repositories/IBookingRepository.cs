using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Domain.Repositories
{
    public interface IBookingRepository : IGenericRepository<BookingEntity> { }
}
