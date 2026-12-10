using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Domain.Repositories
{
    public interface IUnitOfWork
    {
        IGenericRepository<TEntity> Repository<TEntity>() where TEntity : class;
        IGenericRepository<User> Users { get; }
        IRefreshTokenRepository RefreshTokens { get; }
        IOtpCodeRepository OtpCodes { get; }
        ISavedPassengerRepository SavedPassengers { get; }
        IStaffRepository StaffMembers { get; }
        IStationRepository Stations { get; }
        ITrainRepository Trains { get; }
        ICarriageRepository Carriages { get; }
        ISeatRepository Seats { get; }
        ITicketWindowRepository TicketWindows { get; }
        IRouteRepository Routes { get; }
        IRouteStopRepository RouteStops { get; }
        ITrainScheduleRepository TrainSchedules { get; }
        ITrainRunRepository TrainRuns { get; }
        ITrainRunStopRepository TrainRunStops { get; }
        IFareRuleRepository FareRules { get; }
        IBookingRepository Bookings { get; }
        ISeatHoldRepository SeatHolds { get; }
        ITicketRepository Tickets { get; }
        IFineRepository Fines { get; }
        ITicketScanLogRepository TicketScanLogs { get; }
        IConductorAssignmentRepository ConductorAssignments { get; }
        ILoyaltyAccountRepository LoyaltyAccounts { get; }
        IPointTransactionRepository PointTransactions { get; }
        IRewardRepository Rewards { get; }
        IRewardRedemptionRepository RewardRedemptions { get; }
        INotificationRepository Notifications { get; }
        IComplaintRepository Complaints { get; }
        ITripRatingRepository TripRatings { get; }
        ISupportConversationRepository SupportConversations { get; }
        ISupportMessageRepository SupportMessages { get; }
        Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
    }
}
