using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class UnitOfWork : IUnitOfWork
    {
        private readonly AppDbContext _context;
        private readonly Dictionary<Type, object> _repositories = new();

        public UnitOfWork(AppDbContext context)
        {
            _context = context;
        }

        public IGenericRepository<TEntity> Repository<TEntity>() where TEntity : class
        {
            var type = typeof(TEntity);
            if (_repositories.TryGetValue(type, out var existingRepository))
            {
                return (IGenericRepository<TEntity>)existingRepository;
            }

            var repository = new GenericRepository<TEntity>(_context);
            _repositories.Add(type, repository);
            return repository;
        }

        public IGenericRepository<User> Users => Repository<User>();
        public IRefreshTokenRepository RefreshTokens => (IRefreshTokenRepository)GetDedicatedRepository(typeof(RefreshToken));
        public IOtpCodeRepository OtpCodes => (IOtpCodeRepository)GetDedicatedRepository(typeof(OtpCode));
        public ISavedPassengerRepository SavedPassengers => (ISavedPassengerRepository)GetDedicatedRepository(typeof(SavedPassenger));
        public IStaffRepository StaffMembers => (IStaffRepository)GetDedicatedRepository(typeof(Staff));
        public IStationRepository Stations => (IStationRepository)GetDedicatedRepository(typeof(Station));
        public ITrainRepository Trains => (ITrainRepository)GetDedicatedRepository(typeof(Train));
        public ICarriageRepository Carriages => (ICarriageRepository)GetDedicatedRepository(typeof(Carriage));
        public ISeatRepository Seats => (ISeatRepository)GetDedicatedRepository(typeof(Seat));
        public ITicketWindowRepository TicketWindows => (ITicketWindowRepository)GetDedicatedRepository(typeof(TicketWindow));
        public IRouteRepository Routes => (IRouteRepository)GetDedicatedRepository(typeof(Route));
        public IRouteStopRepository RouteStops => (IRouteStopRepository)GetDedicatedRepository(typeof(RouteStop));
        public ITrainScheduleRepository TrainSchedules => (ITrainScheduleRepository)GetDedicatedRepository(typeof(TrainSchedule));
        public ITrainRunRepository TrainRuns => (ITrainRunRepository)GetDedicatedRepository(typeof(TrainRun));
        public ITrainRunStopRepository TrainRunStops => (ITrainRunStopRepository)GetDedicatedRepository(typeof(TrainRunStop));
        public IFareRuleRepository FareRules => (IFareRuleRepository)GetDedicatedRepository(typeof(FareRule));
        public IBookingRepository Bookings => (IBookingRepository)GetDedicatedRepository(typeof(BookingEntity));
        public ISeatHoldRepository SeatHolds => (ISeatHoldRepository)GetDedicatedRepository(typeof(SeatHold));
        public ITicketRepository Tickets => (ITicketRepository)GetDedicatedRepository(typeof(Ticket));
        public IFineRepository Fines => (IFineRepository)GetDedicatedRepository(typeof(Fine));
        public ITicketScanLogRepository TicketScanLogs => (ITicketScanLogRepository)GetDedicatedRepository(typeof(TicketScanLog));
        public IConductorAssignmentRepository ConductorAssignments => (IConductorAssignmentRepository)GetDedicatedRepository(typeof(ConductorAssignment));
        public ILoyaltyAccountRepository LoyaltyAccounts => (ILoyaltyAccountRepository)GetDedicatedRepository(typeof(LoyaltyAccount));
        public IPointTransactionRepository PointTransactions => (IPointTransactionRepository)GetDedicatedRepository(typeof(PointTransaction));
        public IRewardRepository Rewards => (IRewardRepository)GetDedicatedRepository(typeof(Reward));
        public IRewardRedemptionRepository RewardRedemptions => (IRewardRedemptionRepository)GetDedicatedRepository(typeof(RewardRedemption));
        public INotificationRepository Notifications => (INotificationRepository)GetDedicatedRepository(typeof(Notification));
        public IComplaintRepository Complaints => (IComplaintRepository)GetDedicatedRepository(typeof(Complaint));
        public ITripRatingRepository TripRatings => (ITripRatingRepository)GetDedicatedRepository(typeof(TripRating));
        public ISupportConversationRepository SupportConversations => (ISupportConversationRepository)GetDedicatedRepository(typeof(SupportConversation));
        public ISupportMessageRepository SupportMessages => (ISupportMessageRepository)GetDedicatedRepository(typeof(SupportMessage));

        private object GetDedicatedRepository(Type entityType)
        {
            if (_repositories.TryGetValue(entityType, out var existing))
                return existing;

            object repository = entityType switch
            {
                Type type when type == typeof(RefreshToken) => new RefreshTokenRepository(_context),
                Type type when type == typeof(OtpCode) => new OtpCodeRepository(_context),
                Type type when type == typeof(SavedPassenger) => new SavedPassengerRepository(_context),
                Type type when type == typeof(Staff) => new StaffRepository(_context),
                Type type when type == typeof(Station) => new StationRepository(_context),
                Type type when type == typeof(Train) => new TrainRepository(_context),
                Type type when type == typeof(Carriage) => new CarriageRepository(_context),
                Type type when type == typeof(Seat) => new SeatRepository(_context),
                Type type when type == typeof(TicketWindow) => new TicketWindowRepository(_context),
                Type type when type == typeof(Route) => new RouteRepository(_context),
                Type type when type == typeof(RouteStop) => new RouteStopRepository(_context),
                Type type when type == typeof(TrainSchedule) => new TrainScheduleRepository(_context),
                Type type when type == typeof(TrainRun) => new TrainRunRepository(_context),
                Type type when type == typeof(TrainRunStop) => new TrainRunStopRepository(_context),
                Type type when type == typeof(FareRule) => new FareRuleRepository(_context),
                Type type when type == typeof(BookingEntity) => new BookingRepository(_context),
                Type type when type == typeof(SeatHold) => new SeatHoldRepository(_context),
                Type type when type == typeof(Ticket) => new TicketRepository(_context),
                Type type when type == typeof(Fine) => new FineRepository(_context),
                Type type when type == typeof(TicketScanLog) => new TicketScanLogRepository(_context),
                Type type when type == typeof(ConductorAssignment) => new ConductorAssignmentRepository(_context),
                Type type when type == typeof(LoyaltyAccount) => new LoyaltyAccountRepository(_context),
                Type type when type == typeof(PointTransaction) => new PointTransactionRepository(_context),
                Type type when type == typeof(Reward) => new RewardRepository(_context),
                Type type when type == typeof(RewardRedemption) => new RewardRedemptionRepository(_context),
                Type type when type == typeof(Notification) => new NotificationRepository(_context),
                Type type when type == typeof(Complaint) => new ComplaintRepository(_context),
                Type type when type == typeof(TripRating) => new TripRatingRepository(_context),
                Type type when type == typeof(SupportConversation) => new SupportConversationRepository(_context),
                Type type when type == typeof(SupportMessage) => new SupportMessageRepository(_context),
                _ => throw new ArgumentOutOfRangeException(nameof(entityType), entityType, "No dedicated repository is registered.")
            };

            _repositories.Add(entityType, repository);
            return repository;
        }

        public Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            return _context.SaveChangesAsync(cancellationToken);
        }

    }
}
