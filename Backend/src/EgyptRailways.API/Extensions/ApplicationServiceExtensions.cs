using EgyptRailways.API.Services;
using EgyptRailways.Application.Mappings;
using EgyptRailways.Application.Services;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Repositories;

namespace EgyptRailways.API.Extensions
{
    public static class ApplicationServiceExtensions
    {
        public static IServiceCollection AddApplicationServices(this IServiceCollection services)
        {
            services.AddHostedService<SeatHoldExpirationService>();
            services.AddHostedService<TripRunGenerationService>();
            services.AddHostedService<TicketLifecycleService>();
            services.AddHostedService<TrackingUpdatesService>();

            services.AddScoped(typeof(IGenericRepository<>), typeof(GenericRepository<>));
            services.AddScoped<IUnitOfWork, UnitOfWork>();
            services.AddScoped<IUserRepository, UserRepository>();
            services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
            services.AddScoped<IOtpCodeRepository, OtpCodeRepository>();
            services.AddScoped<ISavedPassengerRepository, SavedPassengerRepository>();
            services.AddScoped<IStaffRepository, StaffRepository>();
            services.AddScoped<IStationRepository, StationRepository>();
            services.AddScoped<ITrainRepository, TrainRepository>();
            services.AddScoped<ICarriageRepository, CarriageRepository>();
            services.AddScoped<ISeatRepository, SeatRepository>();
            services.AddScoped<ITicketWindowRepository, TicketWindowRepository>();
            services.AddScoped<IRouteRepository, RouteRepository>();
            services.AddScoped<IRouteStopRepository, RouteStopRepository>();
            services.AddScoped<ITrainScheduleRepository, TrainScheduleRepository>();
            services.AddScoped<ITrainRunRepository, TrainRunRepository>();
            services.AddScoped<ITrainRunStopRepository, TrainRunStopRepository>();
            services.AddScoped<IFareRuleRepository, FareRuleRepository>();
            services.AddScoped<IBookingRepository, BookingRepository>();
            services.AddScoped<ISeatHoldRepository, SeatHoldRepository>();
            services.AddScoped<ITicketRepository, TicketRepository>();
            services.AddScoped<IFineRepository, FineRepository>();
            services.AddScoped<ITicketScanLogRepository, TicketScanLogRepository>();
            services.AddScoped<IConductorAssignmentRepository, ConductorAssignmentRepository>();
            services.AddScoped<ILoyaltyAccountRepository, LoyaltyAccountRepository>();
            services.AddScoped<IPointTransactionRepository, PointTransactionRepository>();
            services.AddScoped<IRewardRepository, RewardRepository>();
            services.AddScoped<IRewardRedemptionRepository, RewardRedemptionRepository>();
            services.AddScoped<INotificationRepository, NotificationRepository>();
            services.AddScoped<IComplaintRepository, ComplaintRepository>();
            services.AddScoped<ITripRatingRepository, TripRatingRepository>();
            services.AddScoped<ISupportConversationRepository, SupportConversationRepository>();
            services.AddScoped<ISupportMessageRepository, SupportMessageRepository>();

            services.AddAutoMapper(configuration => { }, typeof(DomainProfile));
            services.AddScoped<AuthService>();
            services.AddScoped<UserService>();
            services.AddScoped<TokenService>();
            services.AddScoped<TravelService>();
            services.AddScoped<TicketService>();
            services.AddScoped<TrackingService>();
            services.AddScoped<NotificationService>();
            services.AddScoped<HealthService>();
            services.AddScoped<StaffAuthenticationService>();
            services.AddScoped<StaffAdministrationService>();
            services.AddScoped<CashierService>();
            services.AddScoped<ConductorService>();
            services.AddScoped<IAccountService, AccountService>();
            services.AddScoped<IRewardsService, RewardsService>();
            services.AddScoped<SupportService>();

            // CORS Policy (Production Ready)
            services.AddCors(options =>
            {
                options.AddPolicy("AllowAll", policy =>
                {
                    policy
                        .AllowAnyOrigin()
                        .AllowAnyMethod()
                        .AllowAnyHeader();
                });
            });

            return services;
        }
    }
}
