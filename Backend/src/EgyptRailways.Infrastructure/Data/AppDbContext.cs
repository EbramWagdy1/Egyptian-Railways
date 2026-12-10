using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using System.Reflection.Emit;

namespace EgyptRailways.Infrastructure.Data
{
    public class AppDbContext : IdentityDbContext<User, IdentityRole<Guid>, Guid>
    {
        public DbSet<User> ApplicationUsers { get; set; }
        public DbSet<RefreshToken> RefreshTokens { get; set; }
        public DbSet<OtpCode> OtpCodes { get; set; }
        public DbSet<SavedPassenger> SavedPassengers { get; set; }
        public DbSet<Staff> StaffMembers { get; set; }
        public DbSet<Station> Stations { get; set; }
        public DbSet<Carriage> Carriages { get; set; }
        public DbSet<Seat> Seats { get; set; }
        public DbSet<TicketWindow> TicketWindows { get; set; }
        public DbSet<Train> Trains { get; set; }
        public DbSet<Route> Routes { get; set; }
        public DbSet<RouteStop> RouteStops { get; set; }
        public DbSet<TrainSchedule> TrainSchedules { get; set; }
        public DbSet<TrainRun> TrainRuns { get; set; }
        public DbSet<TrainRunStop> TrainRunStops { get; set; }
        public DbSet<FareRule> FareRules { get; set; }
        public DbSet<Booking> Bookings { get; set; }
        public DbSet<SeatHold> SeatHolds { get; set; }
        public DbSet<SeatAlert> SeatAlerts { get; set; }
        public DbSet<Ticket> Tickets { get; set; }
        public DbSet<Fine> Fines { get; set; }
        public DbSet<TicketScanLog> TicketScanLogs { get; set; }
        public DbSet<ConductorAssignment> ConductorAssignments { get; set; }
        public DbSet<ConductorIncidentNote> ConductorIncidentNotes { get; set; }
        public DbSet<CashierShift> CashierShifts { get; set; }
        public DbSet<CashierTransaction> CashierTransactions { get; set; }
        public DbSet<LoyaltyAccount> LoyaltyAccounts { get; set; }
        public DbSet<PointTransaction> PointTransactions { get; set; }
        public DbSet<Reward> Rewards { get; set; }
        public DbSet<RewardRedemption> RewardRedemptions { get; set; }
        public DbSet<Notification> Notifications { get; set; }
        public DbSet<Complaint> Complaints { get; set; }
        public DbSet<TripRating> TripRatings { get; set; }
        public DbSet<SupportConversation> SupportConversations { get; set; }
        public DbSet<SupportMessage> SupportMessages { get; set; }

        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        protected override void OnModelCreating(ModelBuilder builder)
        {
            base.OnModelCreating(builder);

            builder.Entity<User>().ToTable("Users");
            builder.Entity<IdentityRole<Guid>>().ToTable("Roles");
            builder.Entity<IdentityUserRole<Guid>>().ToTable("UserRoles");
            builder.Entity<IdentityUserClaim<Guid>>().ToTable("UserClaims");
            builder.Entity<IdentityUserLogin<Guid>>().ToTable("UserLogins");
            builder.Entity<IdentityRoleClaim<Guid>>().ToTable("RoleClaims");
            builder.Entity<IdentityUserToken<Guid>>().ToTable("UserTokens");

            builder.Entity<User>().ToTable("Users")
                .Ignore(u => u.PhoneNumberConfirmed)
                .Ignore(u => u.TwoFactorEnabled);
            builder.Entity<User>()
                .Property(user => user.ReferralCode)
                .HasMaxLength(12);
            builder.Entity<User>()
                .HasIndex(user => user.ReferralCode)
                .IsUnique()
                .HasFilter("[ReferralCode] IS NOT NULL");
            builder.Entity<User>()
                .HasOne<User>()
                .WithMany()
                .HasForeignKey(user => user.ReferredByUserId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<Booking>()
                .HasIndex(booking => new { booking.BookerUserId, booking.IdempotencyKey })
                .IsUnique()
                .HasFilter("[IdempotencyKey] IS NOT NULL");
            builder.Entity<Booking>()
                .HasIndex(booking => booking.Reference)
                .IsUnique();
            builder.Entity<Station>()
                .Property(station => station.Region)
                .HasDefaultValue("Cairo");
            builder.Entity<TrainRun>()
                .HasIndex(run => new { run.TrainScheduleId, run.TravelDate })
                .IsUnique();
            builder.Entity<TrainRun>()
                .HasIndex(run => run.TravelDate);
            builder.Entity<TrainRunStop>()
                .HasIndex(stop => new { stop.TrainRunId, stop.RouteStopId })
                .IsUnique();
            builder.Entity<RouteStop>()
                .Property(stop => stop.DistanceFromPreviousKm)
                .HasPrecision(8, 1);
            builder.Entity<SeatAlert>()
                .HasIndex(alert => new { alert.UserId, alert.TrainRunId })
                .IsUnique();
            builder.Entity<SeatAlert>()
                .HasOne(alert => alert.User)
                .WithMany()
                .HasForeignKey(alert => alert.UserId);
            builder.Entity<SeatAlert>()
                .HasOne(alert => alert.TrainRun)
                .WithMany()
                .HasForeignKey(alert => alert.TrainRunId);
            builder.Entity<TripRating>()
                .ToTable(table => table.HasCheckConstraint(
                    "CK_TripRatings_Stars",
                    "[Stars] >= 1 AND [Stars] <= 5"));

            builder.Entity<LoyaltyAccount>(entity =>
            {
                entity.HasKey(la => la.UserId);
                entity.HasOne(la => la.User)
                      .WithOne()
                      .HasForeignKey<LoyaltyAccount>(la => la.UserId);
            });

            builder.Entity<Staff>(entity =>
            {
                entity.HasKey(staff => staff.UserId);
                entity.Property(staff => staff.EmployeeCode).HasMaxLength(30);
                entity.HasIndex(staff => staff.EmployeeCode).IsUnique();
                entity.HasOne(staff => staff.User)
                      .WithOne(user => user.Staff)
                      .HasForeignKey<Staff>(staff => staff.UserId);
            });

            builder.Entity<CashierShift>()
                .HasIndex(shift => new { shift.CashierUserId, shift.TicketWindowId, shift.ClosedAtUtc });
            builder.Entity<CashierShift>()
                .HasOne(shift => shift.Cashier)
                .WithMany()
                .HasForeignKey(shift => shift.CashierUserId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<CashierShift>()
                .HasOne(shift => shift.Station)
                .WithMany()
                .HasForeignKey(shift => shift.StationId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<CashierShift>()
                .HasOne(shift => shift.TicketWindow)
                .WithMany()
                .HasForeignKey(shift => shift.TicketWindowId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<CashierTransaction>()
                .HasOne(transaction => transaction.Shift)
                .WithMany()
                .HasForeignKey(transaction => transaction.ShiftId)
                .OnDelete(DeleteBehavior.Cascade);
            builder.Entity<CashierTransaction>()
                .HasOne(transaction => transaction.Cashier)
                .WithMany()
                .HasForeignKey(transaction => transaction.CashierUserId)
                .OnDelete(DeleteBehavior.NoAction);

            builder.Entity<ConductorAssignment>()
                .HasIndex(assignment => new { assignment.TrainRunId, assignment.CarriageId })
                .IsUnique();

            builder.Entity<ConductorAssignment>()
                .HasOne(assignment => assignment.Carriage)
                .WithMany()
                .HasForeignKey(assignment => assignment.CarriageId)
                .OnDelete(DeleteBehavior.NoAction);

            builder.Entity<ConductorIncidentNote>()
                .Property(note => note.Text)
                .HasMaxLength(1000);
            builder.Entity<ConductorIncidentNote>()
                .HasOne<User>()
                .WithMany()
                .HasForeignKey(note => note.StaffUserId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<ConductorIncidentNote>()
                .HasOne<TrainRun>()
                .WithMany()
                .HasForeignKey(note => note.TrainRunId)
                .OnDelete(DeleteBehavior.NoAction);
            builder.Entity<ConductorIncidentNote>()
                .HasOne<Ticket>()
                .WithMany()
                .HasForeignKey(note => note.TicketId)
                .OnDelete(DeleteBehavior.NoAction);

            builder.Entity<SeatHold>()
                .HasOne(hold => hold.Seat)
                .WithMany()
                .HasForeignKey(hold => hold.SeatId)
                .OnDelete(DeleteBehavior.NoAction);

            builder.Entity<TrainRunStop>()
                .HasOne(stop => stop.RouteStop)
                .WithMany()
                .HasForeignKey(stop => stop.RouteStopId)
                .OnDelete(DeleteBehavior.NoAction);

            builder.Entity<Ticket>(entity =>
            {
                entity.HasOne(ticket => ticket.Seat)
                      .WithMany()
                      .HasForeignKey(ticket => ticket.SeatId)
                      .OnDelete(DeleteBehavior.NoAction);

                entity.HasOne(ticket => ticket.FromStop)
                      .WithMany()
                      .HasForeignKey(ticket => ticket.FromRouteStopId)
                      .OnDelete(DeleteBehavior.NoAction);

                entity.HasOne(ticket => ticket.TrainRun)
                      .WithMany(run => run.Tickets)
                      .HasForeignKey(ticket => ticket.TrainRunId)
                      .OnDelete(DeleteBehavior.NoAction);

                entity.HasOne(ticket => ticket.ToStop)
                      .WithMany()
                      .HasForeignKey(ticket => ticket.ToRouteStopId)
                      .OnDelete(DeleteBehavior.NoAction);
            });

            new DbInitializer(builder).Seed();
        }
    }
}
