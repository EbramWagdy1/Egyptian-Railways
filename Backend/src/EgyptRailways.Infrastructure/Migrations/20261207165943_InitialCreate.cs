using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace EgyptRailways.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "FareRules",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FromStationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ToStationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Class = table.Column<int>(type: "int", nullable: false),
                    Category = table.Column<int>(type: "int", nullable: false),
                    Price = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    EffectiveFrom = table.Column<DateOnly>(type: "date", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FareRules", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "OtpCodes",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Destination = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Purpose = table.Column<int>(type: "int", nullable: false),
                    CodeHash = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    ExpiresAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Attempts = table.Column<int>(type: "int", nullable: false),
                    ConsumedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_OtpCodes", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "PointTransactions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Points = table.Column<int>(type: "int", nullable: false),
                    Reason = table.Column<int>(type: "int", nullable: false),
                    ReferenceId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PointTransactions", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Rewards",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Code = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    TitleAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    TitleEn = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Type = table.Column<int>(type: "int", nullable: false),
                    PointsCost = table.Column<int>(type: "int", nullable: false),
                    ValidForDays = table.Column<int>(type: "int", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Rewards", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Roles",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    ConcurrencyStamp = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Roles", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Routes",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Code = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    NameEn = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Routes", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Stations",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Code = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    NameEn = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    City = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Region = table.Column<string>(type: "nvarchar(max)", nullable: false, defaultValue: "Cairo"),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Stations", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Trains",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Trains", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "RewardRedemptions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RewardId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ExpiresAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UsedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    ExpiredAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    UsedOnBookingId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RewardRedemptions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_RewardRedemptions_Rewards_RewardId",
                        column: x => x.RewardId,
                        principalTable: "Rewards",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "RoleClaims",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    RoleId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ClaimType = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ClaimValue = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RoleClaims", x => x.Id);
                    table.ForeignKey(
                        name: "FK_RoleClaims_Roles_RoleId",
                        column: x => x.RoleId,
                        principalTable: "Roles",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "RouteStops",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RouteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Sequence = table.Column<int>(type: "int", nullable: false),
                    ArrivalTime = table.Column<TimeOnly>(type: "time", nullable: true),
                    DepartureTime = table.Column<TimeOnly>(type: "time", nullable: true),
                    ArrivalDayOffset = table.Column<int>(type: "int", nullable: false),
                    DepartureDayOffset = table.Column<int>(type: "int", nullable: false),
                    DistanceFromPreviousKm = table.Column<decimal>(type: "decimal(8,1)", precision: 8, scale: 1, nullable: false),
                    DefaultPlatform = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RouteStops", x => x.Id);
                    table.ForeignKey(
                        name: "FK_RouteStops_Routes_RouteId",
                        column: x => x.RouteId,
                        principalTable: "Routes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_RouteStops_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TicketWindows",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<int>(type: "int", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TicketWindows", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TicketWindows_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Carriages",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<int>(type: "int", nullable: false),
                    Class = table.Column<int>(type: "int", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Carriages", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Carriages_Trains_TrainId",
                        column: x => x.TrainId,
                        principalTable: "Trains",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TrainSchedules",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RouteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    DepartureDays = table.Column<int>(type: "int", nullable: false),
                    ValidFrom = table.Column<DateOnly>(type: "date", nullable: false),
                    ValidTo = table.Column<DateOnly>(type: "date", nullable: true),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TrainSchedules", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TrainSchedules_Routes_RouteId",
                        column: x => x.RouteId,
                        principalTable: "Routes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_TrainSchedules_Trains_TrainId",
                        column: x => x.TrainId,
                        principalTable: "Trains",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Seats",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CarriageId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<int>(type: "int", nullable: false),
                    IsWindow = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Seats", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Seats_Carriages_CarriageId",
                        column: x => x.CarriageId,
                        principalTable: "Carriages",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TrainRuns",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainScheduleId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TravelDate = table.Column<DateOnly>(type: "date", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    CancellationReason = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TrainRuns", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TrainRuns_TrainSchedules_TrainScheduleId",
                        column: x => x.TrainScheduleId,
                        principalTable: "TrainSchedules",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "ConductorAssignments",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CarriageId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ConductorAssignments", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ConductorAssignments_Carriages_CarriageId",
                        column: x => x.CarriageId,
                        principalTable: "Carriages",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_ConductorAssignments_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "SeatHolds",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SeatId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FromRouteStopId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ToRouteStopId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ExpiresAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SeatHolds", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SeatHolds_Seats_SeatId",
                        column: x => x.SeatId,
                        principalTable: "Seats",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_SeatHolds_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TrainRunStops",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RouteStopId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Platform = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PlatformChangedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TrainRunStops", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TrainRunStops_RouteStops_RouteStopId",
                        column: x => x.RouteStopId,
                        principalTable: "RouteStops",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_TrainRunStops_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Bookings",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Reference = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    BookerUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    Channel = table.Column<int>(type: "int", nullable: false),
                    CreatedByStaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    IdempotencyKey = table.Column<string>(type: "nvarchar(450)", nullable: true),
                    IdempotencyRequestHash = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    TermsVersion = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    TermsAcceptedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    TotalAmount = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    CancelledAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    CancellationReasonText = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CancellationComment = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    BookerId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Bookings", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Bookings_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CashierShifts",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CashierUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketWindowId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    OpenedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false),
                    ClosedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    OpeningCash = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    CountedCash = table.Column<decimal>(type: "decimal(18,2)", nullable: true),
                    ClosingDifferenceNote = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashierShifts", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CashierShifts_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_CashierShifts_TicketWindows_TicketWindowId",
                        column: x => x.TicketWindowId,
                        principalTable: "TicketWindows",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateTable(
                name: "CashierTransactions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ShiftId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CashierUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Type = table.Column<int>(type: "int", nullable: false),
                    Reference = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Amount = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    Status = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    BookingId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    IdempotencyKey = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    IdempotencyRequestHash = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PassengerName = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashierTransactions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CashierTransactions_CashierShifts_ShiftId",
                        column: x => x.ShiftId,
                        principalTable: "CashierShifts",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Complaints",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Type = table.Column<int>(type: "int", nullable: false),
                    Message = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    Response = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Complaints", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ConductorIncidentNotes",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Text = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ConductorIncidentNotes", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ConductorIncidentNotes_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateTable(
                name: "Fines",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Amount = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    Reason = table.Column<int>(type: "int", nullable: false),
                    IsSettled = table.Column<bool>(type: "bit", nullable: false),
                    SettledAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    SettledByStaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Fines", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "LoyaltyAccounts",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Points = table.Column<int>(type: "int", nullable: false),
                    LifetimePoints = table.Column<int>(type: "int", nullable: false),
                    Tier = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_LoyaltyAccounts", x => x.UserId);
                });

            migrationBuilder.CreateTable(
                name: "Users",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FullName = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    PassengerType = table.Column<int>(type: "int", nullable: false),
                    NationalId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PassportNumber = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Nationality = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ReferralCode = table.Column<string>(type: "nvarchar(12)", maxLength: 12, nullable: true),
                    ReferredByUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    LoyaltyUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    UserName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedUserName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    Email = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedEmail = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    EmailConfirmed = table.Column<bool>(type: "bit", nullable: false),
                    PasswordHash = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    SecurityStamp = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ConcurrencyStamp = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PhoneNumber = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    LockoutEnd = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    LockoutEnabled = table.Column<bool>(type: "bit", nullable: false),
                    AccessFailedCount = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Users", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Users_LoyaltyAccounts_LoyaltyUserId",
                        column: x => x.LoyaltyUserId,
                        principalTable: "LoyaltyAccounts",
                        principalColumn: "UserId");
                    table.ForeignKey(
                        name: "FK_Users_Users_ReferredByUserId",
                        column: x => x.ReferredByUserId,
                        principalTable: "Users",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateTable(
                name: "Notifications",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Type = table.Column<int>(type: "int", nullable: false),
                    TitleAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    TitleEn = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    BodyAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    BodyEn = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    IsRead = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Notifications", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Notifications_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "RefreshTokens",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Token = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Expires = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Created = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Revoked = table.Column<DateTime>(type: "datetime2", nullable: true),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RefreshTokens", x => x.Id);
                    table.ForeignKey(
                        name: "FK_RefreshTokens_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "SavedPassengers",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FullName = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    PassengerType = table.Column<int>(type: "int", nullable: false),
                    NationalId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Nationality = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PassportNumber = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Relationship = table.Column<int>(type: "int", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SavedPassengers", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SavedPassengers_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "SeatAlerts",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SeatAlerts", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SeatAlerts_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_SeatAlerts_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "StaffMembers",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    EmployeeCode = table.Column<string>(type: "nvarchar(30)", maxLength: 30, nullable: false),
                    Role = table.Column<int>(type: "int", nullable: false),
                    HomeStationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketWindowId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    IsActive = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_StaffMembers", x => x.UserId);
                    table.ForeignKey(
                        name: "FK_StaffMembers_Stations_HomeStationId",
                        column: x => x.HomeStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_StaffMembers_TicketWindows_TicketWindowId",
                        column: x => x.TicketWindowId,
                        principalTable: "TicketWindows",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_StaffMembers_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "SupportConversations",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Channel = table.Column<int>(type: "int", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    AssignedAgentUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SupportConversations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SupportConversations_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "UserClaims",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ClaimType = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ClaimValue = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserClaims", x => x.Id);
                    table.ForeignKey(
                        name: "FK_UserClaims_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "UserLogins",
                columns: table => new
                {
                    LoginProvider = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    ProviderKey = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    ProviderDisplayName = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserLogins", x => new { x.LoginProvider, x.ProviderKey });
                    table.ForeignKey(
                        name: "FK_UserLogins_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "UserRoles",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RoleId = table.Column<Guid>(type: "uniqueidentifier", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserRoles", x => new { x.UserId, x.RoleId });
                    table.ForeignKey(
                        name: "FK_UserRoles_Roles_RoleId",
                        column: x => x.RoleId,
                        principalTable: "Roles",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_UserRoles_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "UserTokens",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    LoginProvider = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    Value = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserTokens", x => new { x.UserId, x.LoginProvider, x.Name });
                    table.ForeignKey(
                        name: "FK_UserTokens_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Tickets",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    BookingId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SeatId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FromRouteStopId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ToRouteStopId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SavedPassengerId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    PassengerFullName = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    PassengerType = table.Column<int>(type: "int", nullable: false),
                    PassengerNationalId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PassengerPassportNumber = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PassengerNationality = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Category = table.Column<int>(type: "int", nullable: false),
                    Price = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    QrToken = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    ActivatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    ActivatedByStaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ActivationStationId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ActivationWindowId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CancelledAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    CancellationReason = table.Column<int>(type: "int", nullable: true),
                    UsedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Tickets", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Tickets_Bookings_BookingId",
                        column: x => x.BookingId,
                        principalTable: "Bookings",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Tickets_RouteStops_FromRouteStopId",
                        column: x => x.FromRouteStopId,
                        principalTable: "RouteStops",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_Tickets_RouteStops_ToRouteStopId",
                        column: x => x.ToRouteStopId,
                        principalTable: "RouteStops",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_Tickets_SavedPassengers_SavedPassengerId",
                        column: x => x.SavedPassengerId,
                        principalTable: "SavedPassengers",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_Tickets_Seats_SeatId",
                        column: x => x.SeatId,
                        principalTable: "Seats",
                        principalColumn: "Id");
                    table.ForeignKey(
                        name: "FK_Tickets_TrainRuns_TrainRunId",
                        column: x => x.TrainRunId,
                        principalTable: "TrainRuns",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateTable(
                name: "SupportMessages",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ConversationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Sender = table.Column<int>(type: "int", nullable: false),
                    SenderUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Content = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SupportMessages", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SupportMessages_SupportConversations_ConversationId",
                        column: x => x.ConversationId,
                        principalTable: "SupportConversations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TicketScanLogs",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RawCode = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    TrainRunId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    StaffUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    StationId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Purpose = table.Column<int>(type: "int", nullable: false),
                    Result = table.Column<int>(type: "int", nullable: false),
                    Source = table.Column<int>(type: "int", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TicketScanLogs", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TicketScanLogs_Tickets_TicketId",
                        column: x => x.TicketId,
                        principalTable: "Tickets",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateTable(
                name: "TripRatings",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TicketId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Stars = table.Column<byte>(type: "tinyint", nullable: false),
                    Tags = table.Column<int>(type: "int", nullable: false),
                    Comment = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TripRatings", x => x.Id);
                    table.CheckConstraint("CK_TripRatings_Stars", "[Stars] >= 1 AND [Stars] <= 5");
                    table.ForeignKey(
                        name: "FK_TripRatings_Tickets_TicketId",
                        column: x => x.TicketId,
                        principalTable: "Tickets",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.InsertData(
                table: "FareRules",
                columns: new[] { "Id", "Category", "Class", "CreatedAtUtc", "EffectiveFrom", "FromStationId", "IsActive", "Price", "ToStationId" },
                values: new object[,]
                {
                    { new Guid("a4000000-0000-0000-0000-000000000001"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000002"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000003"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000004"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000005"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000006"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000007"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000008"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000009"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000010"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000011"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000012"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000013"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000014"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000015"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000016"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000017"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000018"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000019"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000020"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000021"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000022"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000023"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000024"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000025"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000026"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000027"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000028"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000029"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000030"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000031"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000032"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000033"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000034"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000035"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000036"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000037"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000038"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000039"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000040"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000041"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000042"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000043"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000044"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000045"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000046"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000047"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000048"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000049"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000050"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000051"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000052"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000053"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000054"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000055"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000056"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000057"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000058"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000059"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000060"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000061"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000062"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000063"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000064"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000065"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000066"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000067"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000068"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000069"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000070"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000071"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000072"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000073"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000074"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000075"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000076"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000077"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000078"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000079"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000080"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000081"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000082"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000083"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000084"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000085"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000086"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000087"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000088"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000089"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000090"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a4000000-0000-0000-0000-000000000091"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000092"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000093"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000094"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000095"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000096"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a4000000-0000-0000-0000-000000000097"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000098"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000099"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000100"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000101"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000102"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000103"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000104"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000105"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000106"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000107"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000108"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000109"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000110"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000111"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000112"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000113"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000114"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000115"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000116"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000117"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000118"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000119"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000120"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000003"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000121"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000122"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000123"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000124"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000125"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000126"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a4000000-0000-0000-0000-000000000127"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000128"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000129"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000130"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000131"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000132"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000133"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000134"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000135"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000136"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000137"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000138"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000139"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000140"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000141"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000142"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000143"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000144"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000007"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000145"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000146"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000147"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000148"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000149"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000150"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a4000000-0000-0000-0000-000000000151"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000152"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000153"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000154"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000155"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000156"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000157"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000158"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000159"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000160"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000161"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000162"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000009"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000163"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000164"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000165"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000166"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000167"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000168"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a4000000-0000-0000-0000-000000000169"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000170"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000171"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000172"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000173"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000174"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000018"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000175"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000176"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000177"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000178"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000179"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000180"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000017"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000181"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000182"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000183"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000184"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000185"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000186"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000187"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000188"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000189"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000190"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000191"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000192"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000193"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000194"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000195"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000196"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000197"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000198"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000199"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000200"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000201"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000202"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000203"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000204"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000205"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000206"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000207"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000208"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000209"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000210"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000211"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000212"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000213"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 210m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000214"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 168.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000215"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 360m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000216"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 288.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000217"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000218"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000219"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 245m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000220"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 196.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000221"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 420m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000222"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000001"), true, 336.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000223"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000224"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000225"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000226"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000227"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000228"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000229"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000230"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000231"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000232"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000233"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000234"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000235"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000236"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000237"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000238"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000239"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000240"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000241"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000242"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000243"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000244"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000245"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000246"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000247"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000248"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000249"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000250"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000251"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000252"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000253"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000254"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000255"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 210m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000256"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 168.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000257"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 360m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000258"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 288.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000259"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000260"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000261"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000262"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000263"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000264"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000265"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000266"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000267"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000268"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000269"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000270"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000271"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000272"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000273"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000274"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000275"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000276"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000277"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000278"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000279"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000280"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000281"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000282"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000283"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000284"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000285"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000286"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000287"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000288"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000289"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000290"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000291"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000292"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000293"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000294"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000295"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000296"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000297"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000298"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000299"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000300"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000301"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000302"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000303"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000304"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000305"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000306"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000307"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000308"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000309"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000310"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000311"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000312"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000313"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000314"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000315"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000316"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000317"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000318"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000319"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000320"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000321"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000322"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000323"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000324"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000325"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000326"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000327"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000328"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000329"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000330"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000331"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000332"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000333"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000334"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000335"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000336"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000337"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000338"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000339"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000340"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000341"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000342"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000343"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000344"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000345"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000346"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000347"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000348"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a4000000-0000-0000-0000-000000000349"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000350"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000351"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000352"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000353"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000354"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a4000000-0000-0000-0000-000000000355"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000356"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000357"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000358"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000359"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000360"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000361"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000362"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000363"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000364"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000365"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000366"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000367"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000368"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000369"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000370"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000371"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000372"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000373"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000374"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000375"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000376"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000377"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000378"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000379"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000380"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000381"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 210m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000382"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 168.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000383"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 360m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000384"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 288.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000385"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000386"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000387"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 245m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000388"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 196.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000389"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 420m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000390"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000020"), true, 336.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000391"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000392"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000393"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000394"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000395"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000396"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a4000000-0000-0000-0000-000000000397"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000398"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000399"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000400"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000401"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000402"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000403"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000404"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000405"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000406"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000407"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000408"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000409"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000410"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000411"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000412"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000413"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000414"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000415"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000416"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000417"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000418"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000419"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000420"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000421"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000422"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000423"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 210m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000424"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 168.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000425"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 360m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000426"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000021"), true, 288.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000427"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000428"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000429"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000430"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000431"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000432"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a4000000-0000-0000-0000-000000000433"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000434"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000435"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000436"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000437"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000438"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000439"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000440"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000441"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000442"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000443"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000444"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000445"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000446"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000447"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000448"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000449"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000450"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000451"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 100m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000452"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 80.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000453"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 175m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000454"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 140.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000455"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 300m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000456"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000011"), true, 240.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000457"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000458"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000459"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000460"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000461"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000462"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a4000000-0000-0000-0000-000000000463"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000464"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000465"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000466"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000467"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000468"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000469"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000470"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000471"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000472"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000473"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000474"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000475"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 80m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000476"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 64.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000477"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 140m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000478"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 112.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000479"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 240m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000480"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000015"), true, 192.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000481"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000482"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000483"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000484"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000485"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000486"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a4000000-0000-0000-0000-000000000487"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000488"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000489"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000490"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000491"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000492"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000493"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000494"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000495"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 105m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000496"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 84.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000497"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 180m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000498"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000013"), true, 144.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000499"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000500"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000501"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000502"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000503"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000504"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a4000000-0000-0000-0000-000000000505"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 40m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000506"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 32.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000507"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 70m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000508"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 56.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000509"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 120m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000510"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000014"), true, 96.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000511"), 1, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 20m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000512"), 2, 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 16.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000513"), 1, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 35m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000514"), 2, 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 28.0m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000515"), 1, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 60m, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a4000000-0000-0000-0000-000000000516"), 2, 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateOnly(2026, 1, 1), new Guid("a1000000-0000-0000-0000-000000000012"), true, 48.0m, new Guid("a1000000-0000-0000-0000-000000000001") }
                });

            migrationBuilder.InsertData(
                table: "Rewards",
                columns: new[] { "Id", "Code", "CreatedAtUtc", "IsActive", "PointsCost", "TitleAr", "TitleEn", "Type", "ValidForDays" },
                values: new object[,]
                {
                    { new Guid("a0000000-0000-0000-0000-000000000001"), "SEAT_PRIORITY", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 300, "أولوية اختيار المقعد", "Seat selection priority", 1, 1 },
                    { new Guid("a0000000-0000-0000-0000-000000000002"), "EARLY_BOOKING_24H", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 500, "الحجز المبكر لمدة 24 ساعة", "Early booking for 24 hours", 2, 1 }
                });

            migrationBuilder.InsertData(
                table: "Roles",
                columns: new[] { "Id", "ConcurrencyStamp", "Name", "NormalizedName" },
                values: new object[,]
                {
                    { new Guid("00000000-0000-0000-0000-000000001001"), "41ca4e37-9643-490a-a893-70e857fe3b10", "Passenger", "PASSENGER" },
                    { new Guid("00000000-0000-0000-0000-000000001002"), "e52f582a-57c5-4a07-99bb-93889257cb10", "Cashier", "CASHIER" },
                    { new Guid("00000000-0000-0000-0000-000000001003"), "3610a31c-af55-4eda-a0e0-4bf18a45087b", "Conductor", "CONDUCTOR" },
                    { new Guid("00000000-0000-0000-0000-000000001004"), "c78c9109-4500-4836-82d7-982168d6fe2e", "Administrator", "ADMINISTRATOR" }
                });

            migrationBuilder.InsertData(
                table: "Routes",
                columns: new[] { "Id", "Code", "CreatedAtUtc", "IsActive", "NameAr", "NameEn" },
                values: new object[,]
                {
                    { new Guid("a2000000-0000-0000-0000-000000000001"), "CAI-ALX", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "القاهرة - الإسكندرية", "Cairo - Alexandria" },
                    { new Guid("a2000000-0000-0000-0000-000000000002"), "ALX-CAI", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "الإسكندرية - القاهرة", "Alexandria - Cairo" },
                    { new Guid("a2000000-0000-0000-0000-000000000003"), "CAI-ASW", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "القاهرة - أسوان", "Cairo - Aswan" },
                    { new Guid("a2000000-0000-0000-0000-000000000004"), "ASW-CAI", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "أسوان - القاهرة", "Aswan - Cairo" }
                });

            migrationBuilder.InsertData(
                table: "Stations",
                columns: new[] { "Id", "City", "Code", "CreatedAtUtc", "IsActive", "NameAr", "NameEn", "Region" },
                values: new object[,]
                {
                    { new Guid("a1000000-0000-0000-0000-000000000001"), "Cairo", "CAI", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "القاهرة", "Cairo Station", "Cairo" },
                    { new Guid("a1000000-0000-0000-0000-000000000002"), "Bashteel", "BSH", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة قطارات صعيد مصر بمنطقة بشتيل", "Upper Egypt Railway Station", "Cairo" },
                    { new Guid("a1000000-0000-0000-0000-000000000003"), "Alexandria", "ALX", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة الأسكندرية", "Alexandria Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000004"), "Port Said", "PSD", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة بورسعيد", "Port Said Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000005"), "Ismailia", "ISM", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة الإسماعيلية", "Ismailia Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000006"), "Zagazig", "ZAG", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة الزقازيق", "Zagazig Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000007"), "Alexandria", "SBG", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة سيدي جابر", "Sidi Gaber Railway Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000008"), "Suez", "SUE", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة السويس", "Suez Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000009"), "Damanhour", "DMH", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة دمنهور", "Damanhour Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000010"), "Fayoum", "FYM", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة الفيوم", "Fayoum Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000011"), "Qena", "QEN", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة قنا", "Qena Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000012"), "Beni Suef", "BFS", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة بنى سويف", "Beni Suef Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000013"), "Assiut", "ASY", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة أسيوط", "Assiut Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000014"), "Minya", "MNY", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة المنيا", "Minya Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000015"), "Sohag", "SHG", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة سوهاج", "Sohag Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000016"), "Shebin El-Kom", "SHB", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة شبين الكوم", "Shebin El-Kom Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000017"), "Banha", "BNH", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة بنها", "Banha Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000018"), "Tanta", "TNT", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة طنطا", "Tanta Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000019"), "Marsa Matrouh", "MAT", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة مرسى مطروح", "Marsa Matrouh Station", "Delta" },
                    { new Guid("a1000000-0000-0000-0000-000000000020"), "Aswan", "ASW", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة أسوان", "Aswan Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000021"), "Luxor", "LXR", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة الأقصر", "Luxor Station", "UpperEgypt" },
                    { new Guid("a1000000-0000-0000-0000-000000000022"), "Mansoura", "MNS", new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "محطة المنصورة", "Mansoura Station", "Delta" }
                });

            migrationBuilder.InsertData(
                table: "Trains",
                columns: new[] { "Id", "CreatedAtUtc", "IsActive", "Name", "Number" },
                values: new object[,]
                {
                    { new Guid("a5000000-0000-0000-0000-000000000001"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "901", "901" },
                    { new Guid("a5000000-0000-0000-0000-000000000002"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "916", "916" },
                    { new Guid("a5000000-0000-0000-0000-000000000003"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "980", "980" },
                    { new Guid("a5000000-0000-0000-0000-000000000004"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, "981", "981" }
                });

            migrationBuilder.InsertData(
                table: "Users",
                columns: new[] { "Id", "AccessFailedCount", "ConcurrencyStamp", "Email", "EmailConfirmed", "FullName", "IsActive", "LockoutEnabled", "LockoutEnd", "LoyaltyUserId", "NationalId", "Nationality", "NormalizedEmail", "NormalizedUserName", "PassengerType", "PassportNumber", "PasswordHash", "PhoneNumber", "ReferralCode", "ReferredByUserId", "SecurityStamp", "UserName" },
                values: new object[,]
                {
                    { new Guid("b0000000-0000-0000-0000-000000000001"), 0, "staff-seed-concurrency-CASH001", "cashier1@egyrail.gov.eg", true, "أحمد محمود علي", true, false, null, null, null, "EG", "CASHIER1@EGYRAIL.GOV.EG", "CASH001", 1, null, "AQAAAAIAAYagAAAAEOcSLrp15cET/jQSwjE+JzjAXyvmF/Fb9/Qoc96Xg+f2Oo9lQvdJqAaYKBuhTGVi2Q==", "01000000001", null, null, "staff-seed-security-CASH001", "CASH001" },
                    { new Guid("b0000000-0000-0000-0000-000000000002"), 0, "staff-seed-concurrency-CASH002", "cashier2@egyrail.gov.eg", true, "مريم حسن إبراهيم", true, false, null, null, null, "EG", "CASHIER2@EGYRAIL.GOV.EG", "CASH002", 1, null, "AQAAAAIAAYagAAAAEOcSLrp15cET/jQSwjE+JzjAXyvmF/Fb9/Qoc96Xg+f2Oo9lQvdJqAaYKBuhTGVi2Q==", "01000000002", null, null, "staff-seed-security-CASH002", "CASH002" },
                    { new Guid("b0000000-0000-0000-0000-000000000003"), 0, "staff-seed-concurrency-COND001", "conductor1@egyrail.gov.eg", true, "محمد عبد الرحمن", true, false, null, null, null, "EG", "CONDUCTOR1@EGYRAIL.GOV.EG", "COND001", 1, null, "AQAAAAIAAYagAAAAEOcSLrp15cET/jQSwjE+JzjAXyvmF/Fb9/Qoc96Xg+f2Oo9lQvdJqAaYKBuhTGVi2Q==", "01000000003", null, null, "staff-seed-security-COND001", "COND001" },
                    { new Guid("b0000000-0000-0000-0000-000000000004"), 0, "staff-seed-concurrency-COND002", "conductor2@egyrail.gov.eg", true, "سارة خالد مصطفى", true, false, null, null, null, "EG", "CONDUCTOR2@EGYRAIL.GOV.EG", "COND002", 1, null, "AQAAAAIAAYagAAAAEOcSLrp15cET/jQSwjE+JzjAXyvmF/Fb9/Qoc96Xg+f2Oo9lQvdJqAaYKBuhTGVi2Q==", "01000000004", null, null, "staff-seed-security-COND002", "COND002" },
                    { new Guid("b0000000-0000-0000-0000-000000000005"), 0, "admin-seed-concurrency-ADMIN001", "admin@egyrail.gov.eg", true, "إدارة سكك حديد مصر", true, false, null, null, null, "EG", "ADMIN@EGYRAIL.GOV.EG", "ADMIN001", 1, null, "AQAAAAIAAYagAAAAEP5aHwcG2l1GD7w8xUD5OlSH4IHL+o2c+W+LXEf9ipCDniAM4aEKY/KBoMYxquU9zg==", "01000000005", null, null, "admin-seed-security-ADMIN001", "ADMIN001" }
                });

            migrationBuilder.InsertData(
                table: "Carriages",
                columns: new[] { "Id", "Class", "CreatedAtUtc", "Number", "TrainId" },
                values: new object[,]
                {
                    { new Guid("a6000000-0000-0000-0000-000000000101"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1, new Guid("a5000000-0000-0000-0000-000000000001") },
                    { new Guid("a6000000-0000-0000-0000-000000000102"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2, new Guid("a5000000-0000-0000-0000-000000000001") },
                    { new Guid("a6000000-0000-0000-0000-000000000103"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 3, new Guid("a5000000-0000-0000-0000-000000000001") },
                    { new Guid("a6000000-0000-0000-0000-000000000104"), 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 4, new Guid("a5000000-0000-0000-0000-000000000001") },
                    { new Guid("a6000000-0000-0000-0000-000000000105"), 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 5, new Guid("a5000000-0000-0000-0000-000000000001") },
                    { new Guid("a6000000-0000-0000-0000-000000000201"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1, new Guid("a5000000-0000-0000-0000-000000000002") },
                    { new Guid("a6000000-0000-0000-0000-000000000202"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2, new Guid("a5000000-0000-0000-0000-000000000002") },
                    { new Guid("a6000000-0000-0000-0000-000000000203"), 2, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 3, new Guid("a5000000-0000-0000-0000-000000000002") },
                    { new Guid("a6000000-0000-0000-0000-000000000204"), 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 4, new Guid("a5000000-0000-0000-0000-000000000002") },
                    { new Guid("a6000000-0000-0000-0000-000000000205"), 1, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 5, new Guid("a5000000-0000-0000-0000-000000000002") },
                    { new Guid("a6000000-0000-0000-0000-000000000301"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1, new Guid("a5000000-0000-0000-0000-000000000003") },
                    { new Guid("a6000000-0000-0000-0000-000000000302"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2, new Guid("a5000000-0000-0000-0000-000000000003") },
                    { new Guid("a6000000-0000-0000-0000-000000000303"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 3, new Guid("a5000000-0000-0000-0000-000000000003") },
                    { new Guid("a6000000-0000-0000-0000-000000000304"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 4, new Guid("a5000000-0000-0000-0000-000000000003") },
                    { new Guid("a6000000-0000-0000-0000-000000000305"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 5, new Guid("a5000000-0000-0000-0000-000000000003") },
                    { new Guid("a6000000-0000-0000-0000-000000000401"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1, new Guid("a5000000-0000-0000-0000-000000000004") },
                    { new Guid("a6000000-0000-0000-0000-000000000402"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2, new Guid("a5000000-0000-0000-0000-000000000004") },
                    { new Guid("a6000000-0000-0000-0000-000000000403"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 3, new Guid("a5000000-0000-0000-0000-000000000004") },
                    { new Guid("a6000000-0000-0000-0000-000000000404"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 4, new Guid("a5000000-0000-0000-0000-000000000004") },
                    { new Guid("a6000000-0000-0000-0000-000000000405"), 3, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 5, new Guid("a5000000-0000-0000-0000-000000000004") }
                });

            migrationBuilder.InsertData(
                table: "RouteStops",
                columns: new[] { "Id", "ArrivalDayOffset", "ArrivalTime", "CreatedAtUtc", "DefaultPlatform", "DepartureDayOffset", "DepartureTime", "DistanceFromPreviousKm", "RouteId", "Sequence", "StationId" },
                values: new object[,]
                {
                    { new Guid("a3000000-0000-0000-0000-000000000001"), 0, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(7, 0, 0), 0m, new Guid("a2000000-0000-0000-0000-000000000001"), 1, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a3000000-0000-0000-0000-000000000002"), 0, new TimeOnly(7, 43, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(7, 45, 0), 45m, new Guid("a2000000-0000-0000-0000-000000000001"), 2, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a3000000-0000-0000-0000-000000000003"), 0, new TimeOnly(8, 22, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(8, 25, 0), 44m, new Guid("a2000000-0000-0000-0000-000000000001"), 3, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a3000000-0000-0000-0000-000000000004"), 0, new TimeOnly(9, 15, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(9, 18, 0), 64m, new Guid("a2000000-0000-0000-0000-000000000001"), 4, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a3000000-0000-0000-0000-000000000005"), 0, new TimeOnly(10, 10, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(10, 12, 0), 60m, new Guid("a2000000-0000-0000-0000-000000000001"), 5, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a3000000-0000-0000-0000-000000000006"), 0, new TimeOnly(10, 20, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, null, 5m, new Guid("a2000000-0000-0000-0000-000000000001"), 6, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a3000000-0000-0000-0000-000000000007"), 0, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(16, 0, 0), 0m, new Guid("a2000000-0000-0000-0000-000000000002"), 1, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a3000000-0000-0000-0000-000000000008"), 0, new TimeOnly(16, 8, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(16, 10, 0), 5m, new Guid("a2000000-0000-0000-0000-000000000002"), 2, new Guid("a1000000-0000-0000-0000-000000000007") },
                    { new Guid("a3000000-0000-0000-0000-000000000009"), 0, new TimeOnly(16, 58, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(17, 1, 0), 60m, new Guid("a2000000-0000-0000-0000-000000000002"), 3, new Guid("a1000000-0000-0000-0000-000000000009") },
                    { new Guid("a3000000-0000-0000-0000-000000000010"), 0, new TimeOnly(17, 50, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(17, 53, 0), 64m, new Guid("a2000000-0000-0000-0000-000000000002"), 4, new Guid("a1000000-0000-0000-0000-000000000018") },
                    { new Guid("a3000000-0000-0000-0000-000000000011"), 0, new TimeOnly(18, 30, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(18, 32, 0), 44m, new Guid("a2000000-0000-0000-0000-000000000002"), 5, new Guid("a1000000-0000-0000-0000-000000000017") },
                    { new Guid("a3000000-0000-0000-0000-000000000012"), 0, new TimeOnly(19, 20, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, null, 45m, new Guid("a2000000-0000-0000-0000-000000000002"), 6, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a3000000-0000-0000-0000-000000000013"), 0, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(14, 50, 0), 0m, new Guid("a2000000-0000-0000-0000-000000000003"), 1, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a3000000-0000-0000-0000-000000000014"), 0, new TimeOnly(17, 25, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(17, 28, 0), 120m, new Guid("a2000000-0000-0000-0000-000000000003"), 2, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a3000000-0000-0000-0000-000000000015"), 0, new TimeOnly(19, 30, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(19, 35, 0), 135m, new Guid("a2000000-0000-0000-0000-000000000003"), 3, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a3000000-0000-0000-0000-000000000016"), 0, new TimeOnly(22, 15, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(22, 20, 0), 130m, new Guid("a2000000-0000-0000-0000-000000000003"), 4, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a3000000-0000-0000-0000-000000000017"), 1, new TimeOnly(1, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 1, new TimeOnly(1, 5, 0), 120m, new Guid("a2000000-0000-0000-0000-000000000003"), 5, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a3000000-0000-0000-0000-000000000018"), 1, new TimeOnly(3, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 1, new TimeOnly(3, 5, 0), 90m, new Guid("a2000000-0000-0000-0000-000000000003"), 6, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a3000000-0000-0000-0000-000000000019"), 1, new TimeOnly(6, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 1, new TimeOnly(6, 5, 0), 65m, new Guid("a2000000-0000-0000-0000-000000000003"), 7, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a3000000-0000-0000-0000-000000000020"), 1, new TimeOnly(9, 30, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 1, null, 220m, new Guid("a2000000-0000-0000-0000-000000000003"), 8, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a3000000-0000-0000-0000-000000000021"), 0, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(8, 0, 0), 0m, new Guid("a2000000-0000-0000-0000-000000000004"), 1, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a3000000-0000-0000-0000-000000000022"), 0, new TimeOnly(11, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(11, 5, 0), 220m, new Guid("a2000000-0000-0000-0000-000000000004"), 2, new Guid("a1000000-0000-0000-0000-000000000021") },
                    { new Guid("a3000000-0000-0000-0000-000000000023"), 0, new TimeOnly(12, 20, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(12, 25, 0), 65m, new Guid("a2000000-0000-0000-0000-000000000004"), 3, new Guid("a1000000-0000-0000-0000-000000000011") },
                    { new Guid("a3000000-0000-0000-0000-000000000024"), 0, new TimeOnly(14, 20, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(14, 25, 0), 90m, new Guid("a2000000-0000-0000-0000-000000000004"), 4, new Guid("a1000000-0000-0000-0000-000000000015") },
                    { new Guid("a3000000-0000-0000-0000-000000000025"), 0, new TimeOnly(16, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(16, 5, 0), 120m, new Guid("a2000000-0000-0000-0000-000000000004"), 5, new Guid("a1000000-0000-0000-0000-000000000013") },
                    { new Guid("a3000000-0000-0000-0000-000000000026"), 0, new TimeOnly(18, 5, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(18, 10, 0), 130m, new Guid("a2000000-0000-0000-0000-000000000004"), 6, new Guid("a1000000-0000-0000-0000-000000000014") },
                    { new Guid("a3000000-0000-0000-0000-000000000027"), 0, new TimeOnly(20, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, new TimeOnly(20, 5, 0), 135m, new Guid("a2000000-0000-0000-0000-000000000004"), 7, new Guid("a1000000-0000-0000-0000-000000000012") },
                    { new Guid("a3000000-0000-0000-0000-000000000028"), 0, new TimeOnly(22, 0, 0), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 0, null, 120m, new Guid("a2000000-0000-0000-0000-000000000004"), 8, new Guid("a1000000-0000-0000-0000-000000000001") }
                });

            migrationBuilder.InsertData(
                table: "StaffMembers",
                columns: new[] { "UserId", "EmployeeCode", "HomeStationId", "IsActive", "Role", "TicketWindowId" },
                values: new object[,]
                {
                    { new Guid("b0000000-0000-0000-0000-000000000003"), "COND001", new Guid("a1000000-0000-0000-0000-000000000001"), true, 2, null },
                    { new Guid("b0000000-0000-0000-0000-000000000004"), "COND002", new Guid("a1000000-0000-0000-0000-000000000020"), true, 2, null }
                });

            migrationBuilder.InsertData(
                table: "TicketWindows",
                columns: new[] { "Id", "CreatedAtUtc", "IsActive", "Number", "StationId" },
                values: new object[,]
                {
                    { new Guid("a8000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a8000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 2, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a8000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 3, new Guid("a1000000-0000-0000-0000-000000000001") },
                    { new Guid("a8000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a8000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 2, new Guid("a1000000-0000-0000-0000-000000000003") },
                    { new Guid("a8000000-0000-0000-0000-000000002001"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1, new Guid("a1000000-0000-0000-0000-000000000020") },
                    { new Guid("a8000000-0000-0000-0000-000000002002"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 2, new Guid("a1000000-0000-0000-0000-000000000020") }
                });

            migrationBuilder.InsertData(
                table: "TrainSchedules",
                columns: new[] { "Id", "CreatedAtUtc", "DepartureDays", "IsActive", "RouteId", "TrainId", "ValidFrom", "ValidTo" },
                values: new object[,]
                {
                    { new Guid("a9000000-0000-0000-0000-000000000001"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 127, true, new Guid("a2000000-0000-0000-0000-000000000001"), new Guid("a5000000-0000-0000-0000-000000000001"), new DateOnly(2026, 1, 1), null },
                    { new Guid("a9000000-0000-0000-0000-000000000002"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 127, true, new Guid("a2000000-0000-0000-0000-000000000002"), new Guid("a5000000-0000-0000-0000-000000000002"), new DateOnly(2026, 1, 1), null },
                    { new Guid("a9000000-0000-0000-0000-000000000003"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 127, true, new Guid("a2000000-0000-0000-0000-000000000003"), new Guid("a5000000-0000-0000-0000-000000000003"), new DateOnly(2026, 1, 1), null },
                    { new Guid("a9000000-0000-0000-0000-000000000004"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 127, true, new Guid("a2000000-0000-0000-0000-000000000004"), new Guid("a5000000-0000-0000-0000-000000000004"), new DateOnly(2026, 1, 1), null }
                });

            migrationBuilder.InsertData(
                table: "UserRoles",
                columns: new[] { "RoleId", "UserId" },
                values: new object[,]
                {
                    { new Guid("00000000-0000-0000-0000-000000001002"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("00000000-0000-0000-0000-000000001002"), new Guid("b0000000-0000-0000-0000-000000000002") },
                    { new Guid("00000000-0000-0000-0000-000000001003"), new Guid("b0000000-0000-0000-0000-000000000003") },
                    { new Guid("00000000-0000-0000-0000-000000001003"), new Guid("b0000000-0000-0000-0000-000000000004") },
                    { new Guid("00000000-0000-0000-0000-000000001004"), new Guid("b0000000-0000-0000-0000-000000000005") }
                });

            migrationBuilder.InsertData(
                table: "Seats",
                columns: new[] { "Id", "CarriageId", "CreatedAtUtc", "IsWindow", "Number" },
                values: new object[,]
                {
                    { new Guid("a7000000-0000-0000-0000-000000010101"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000010102"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000010103"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000010104"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000010105"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000010106"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000010107"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000010108"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000010109"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000010110"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000010111"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000010112"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000010113"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000010114"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000010115"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000010116"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000010117"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000010118"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000010119"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000010120"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000010121"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000010122"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000010123"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000010124"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000010125"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000010126"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000010127"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000010128"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000010129"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000010130"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000010131"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000010132"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000010133"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000010134"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000010135"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000010136"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000010137"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000010138"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000010139"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000010140"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000010141"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000010142"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000010143"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000010144"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000010145"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000010146"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000010147"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000010148"), new Guid("a6000000-0000-0000-0000-000000000101"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000010201"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000010202"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000010203"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000010204"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000010205"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000010206"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000010207"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000010208"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000010209"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000010210"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000010211"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000010212"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000010213"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000010214"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000010215"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000010216"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000010217"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000010218"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000010219"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000010220"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000010221"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000010222"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000010223"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000010224"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000010225"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000010226"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000010227"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000010228"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000010229"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000010230"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000010231"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000010232"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000010233"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000010234"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000010235"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000010236"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000010237"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000010238"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000010239"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000010240"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000010241"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000010242"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000010243"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000010244"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000010245"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000010246"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000010247"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000010248"), new Guid("a6000000-0000-0000-0000-000000000102"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000010301"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000010302"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000010303"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000010304"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000010305"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000010306"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000010307"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000010308"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000010309"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000010310"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000010311"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000010312"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000010313"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000010314"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000010315"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000010316"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000010317"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000010318"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000010319"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000010320"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000010321"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000010322"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000010323"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000010324"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000010325"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000010326"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000010327"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000010328"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000010329"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000010330"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000010331"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000010332"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000010333"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000010334"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000010335"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000010336"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000010337"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000010338"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000010339"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000010340"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000010341"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000010342"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000010343"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000010344"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000010345"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000010346"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000010347"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000010348"), new Guid("a6000000-0000-0000-0000-000000000103"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000010401"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000010402"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000010403"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000010404"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000010405"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000010406"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000010407"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000010408"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000010409"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000010410"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000010411"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000010412"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000010413"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000010414"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000010415"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000010416"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000010417"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000010418"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000010419"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000010420"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000010421"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000010422"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000010423"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000010424"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000010425"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000010426"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000010427"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000010428"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000010429"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000010430"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000010431"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000010432"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000010433"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000010434"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000010435"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000010436"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000010437"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000010438"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000010439"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000010440"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000010441"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000010442"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000010443"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000010444"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000010445"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000010446"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000010447"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000010448"), new Guid("a6000000-0000-0000-0000-000000000104"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000010501"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000010502"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000010503"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000010504"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000010505"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000010506"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000010507"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000010508"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000010509"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000010510"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000010511"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000010512"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000010513"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000010514"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000010515"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000010516"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000010517"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000010518"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000010519"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000010520"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000010521"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000010522"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000010523"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000010524"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000010525"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000010526"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000010527"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000010528"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000010529"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000010530"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000010531"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000010532"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000010533"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000010534"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000010535"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000010536"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000010537"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000010538"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000010539"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000010540"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000010541"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000010542"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000010543"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000010544"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000010545"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000010546"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000010547"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000010548"), new Guid("a6000000-0000-0000-0000-000000000105"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000020101"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000020102"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000020103"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000020104"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000020105"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000020106"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000020107"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000020108"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000020109"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000020110"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000020111"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000020112"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000020113"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000020114"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000020115"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000020116"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000020117"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000020118"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000020119"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000020120"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000020121"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000020122"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000020123"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000020124"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000020125"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000020126"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000020127"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000020128"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000020129"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000020130"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000020131"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000020132"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000020133"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000020134"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000020135"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000020136"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000020137"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000020138"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000020139"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000020140"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000020141"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000020142"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000020143"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000020144"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000020145"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000020146"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000020147"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000020148"), new Guid("a6000000-0000-0000-0000-000000000201"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000020201"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000020202"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000020203"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000020204"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000020205"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000020206"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000020207"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000020208"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000020209"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000020210"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000020211"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000020212"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000020213"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000020214"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000020215"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000020216"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000020217"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000020218"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000020219"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000020220"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000020221"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000020222"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000020223"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000020224"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000020225"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000020226"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000020227"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000020228"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000020229"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000020230"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000020231"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000020232"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000020233"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000020234"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000020235"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000020236"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000020237"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000020238"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000020239"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000020240"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000020241"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000020242"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000020243"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000020244"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000020245"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000020246"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000020247"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000020248"), new Guid("a6000000-0000-0000-0000-000000000202"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000020301"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000020302"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000020303"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000020304"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000020305"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000020306"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000020307"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000020308"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000020309"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000020310"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000020311"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000020312"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000020313"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000020314"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000020315"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000020316"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000020317"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000020318"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000020319"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000020320"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000020321"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000020322"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000020323"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000020324"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000020325"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000020326"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000020327"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000020328"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000020329"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000020330"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000020331"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000020332"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000020333"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000020334"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000020335"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000020336"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000020337"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000020338"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000020339"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000020340"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000020341"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000020342"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000020343"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000020344"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000020345"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000020346"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000020347"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000020348"), new Guid("a6000000-0000-0000-0000-000000000203"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000020401"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000020402"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000020403"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000020404"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000020405"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000020406"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000020407"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000020408"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000020409"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000020410"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000020411"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000020412"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000020413"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000020414"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000020415"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000020416"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000020417"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000020418"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000020419"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000020420"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000020421"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000020422"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000020423"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000020424"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000020425"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000020426"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000020427"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000020428"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000020429"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000020430"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000020431"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000020432"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000020433"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000020434"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000020435"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000020436"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000020437"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000020438"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000020439"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000020440"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000020441"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000020442"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000020443"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000020444"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000020445"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000020446"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000020447"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000020448"), new Guid("a6000000-0000-0000-0000-000000000204"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000020501"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000020502"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000020503"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000020504"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000020505"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000020506"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000020507"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000020508"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000020509"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000020510"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000020511"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000020512"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000020513"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000020514"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000020515"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000020516"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000020517"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000020518"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000020519"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000020520"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000020521"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000020522"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000020523"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000020524"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000020525"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000020526"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000020527"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000020528"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000020529"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000020530"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000020531"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000020532"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000020533"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000020534"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000020535"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000020536"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000020537"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000020538"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000020539"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000020540"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000020541"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000020542"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000020543"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000020544"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000020545"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000020546"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000020547"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000020548"), new Guid("a6000000-0000-0000-0000-000000000205"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000030101"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000030102"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000030103"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000030104"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000030105"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000030106"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000030107"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000030108"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000030109"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000030110"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000030111"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000030112"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000030113"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000030114"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000030115"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000030116"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000030117"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000030118"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000030119"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000030120"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000030121"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000030122"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000030123"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000030124"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000030125"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000030126"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000030127"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000030128"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000030129"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000030130"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000030131"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000030132"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000030133"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000030134"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000030135"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000030136"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000030137"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000030138"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000030139"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000030140"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000030141"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000030142"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000030143"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000030144"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000030145"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000030146"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000030147"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000030148"), new Guid("a6000000-0000-0000-0000-000000000301"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000030201"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000030202"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000030203"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000030204"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000030205"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000030206"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000030207"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000030208"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000030209"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000030210"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000030211"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000030212"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000030213"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000030214"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000030215"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000030216"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000030217"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000030218"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000030219"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000030220"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000030221"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000030222"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000030223"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000030224"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000030225"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000030226"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000030227"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000030228"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000030229"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000030230"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000030231"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000030232"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000030233"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000030234"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000030235"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000030236"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000030237"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000030238"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000030239"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000030240"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000030241"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000030242"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000030243"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000030244"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000030245"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000030246"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000030247"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000030248"), new Guid("a6000000-0000-0000-0000-000000000302"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000030301"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000030302"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000030303"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000030304"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000030305"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000030306"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000030307"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000030308"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000030309"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000030310"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000030311"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000030312"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000030313"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000030314"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000030315"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000030316"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000030317"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000030318"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000030319"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000030320"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000030321"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000030322"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000030323"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000030324"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000030325"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000030326"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000030327"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000030328"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000030329"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000030330"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000030331"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000030332"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000030333"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000030334"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000030335"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000030336"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000030337"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000030338"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000030339"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000030340"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000030341"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000030342"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000030343"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000030344"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000030345"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000030346"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000030347"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000030348"), new Guid("a6000000-0000-0000-0000-000000000303"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000030401"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000030402"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000030403"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000030404"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000030405"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000030406"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000030407"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000030408"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000030409"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000030410"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000030411"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000030412"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000030413"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000030414"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000030415"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000030416"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000030417"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000030418"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000030419"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000030420"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000030421"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000030422"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000030423"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000030424"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000030425"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000030426"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000030427"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000030428"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000030429"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000030430"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000030431"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000030432"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000030433"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000030434"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000030435"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000030436"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000030437"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000030438"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000030439"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000030440"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000030441"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000030442"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000030443"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000030444"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000030445"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000030446"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000030447"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000030448"), new Guid("a6000000-0000-0000-0000-000000000304"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000030501"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000030502"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000030503"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000030504"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000030505"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000030506"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000030507"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000030508"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000030509"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000030510"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000030511"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000030512"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000030513"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000030514"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000030515"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000030516"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000030517"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000030518"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000030519"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000030520"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000030521"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000030522"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000030523"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000030524"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000030525"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000030526"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000030527"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000030528"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000030529"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000030530"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000030531"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000030532"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000030533"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000030534"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000030535"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000030536"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000030537"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000030538"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000030539"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000030540"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000030541"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000030542"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000030543"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000030544"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000030545"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000030546"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000030547"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000030548"), new Guid("a6000000-0000-0000-0000-000000000305"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000040101"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000040102"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000040103"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000040104"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000040105"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000040106"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000040107"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000040108"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000040109"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000040110"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000040111"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000040112"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000040113"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000040114"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000040115"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000040116"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000040117"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000040118"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000040119"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000040120"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000040121"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000040122"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000040123"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000040124"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000040125"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000040126"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000040127"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000040128"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000040129"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000040130"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000040131"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000040132"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000040133"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000040134"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000040135"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000040136"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000040137"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000040138"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000040139"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000040140"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000040141"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000040142"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000040143"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000040144"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000040145"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000040146"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000040147"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000040148"), new Guid("a6000000-0000-0000-0000-000000000401"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000040201"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000040202"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000040203"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000040204"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000040205"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000040206"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000040207"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000040208"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000040209"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000040210"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000040211"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000040212"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000040213"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000040214"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000040215"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000040216"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000040217"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000040218"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000040219"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000040220"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000040221"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000040222"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000040223"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000040224"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000040225"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000040226"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000040227"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000040228"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000040229"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000040230"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000040231"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000040232"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000040233"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000040234"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000040235"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000040236"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000040237"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000040238"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000040239"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000040240"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000040241"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000040242"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000040243"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000040244"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000040245"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000040246"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000040247"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000040248"), new Guid("a6000000-0000-0000-0000-000000000402"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000040301"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000040302"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000040303"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000040304"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000040305"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000040306"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000040307"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000040308"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000040309"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000040310"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000040311"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000040312"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000040313"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000040314"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000040315"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000040316"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000040317"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000040318"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000040319"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000040320"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000040321"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000040322"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000040323"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000040324"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000040325"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000040326"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000040327"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000040328"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000040329"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000040330"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000040331"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000040332"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000040333"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000040334"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000040335"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000040336"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000040337"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000040338"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000040339"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000040340"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000040341"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000040342"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000040343"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000040344"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000040345"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000040346"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000040347"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000040348"), new Guid("a6000000-0000-0000-0000-000000000403"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000040401"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000040402"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000040403"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000040404"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000040405"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000040406"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000040407"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000040408"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000040409"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000040410"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000040411"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000040412"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000040413"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000040414"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000040415"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000040416"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000040417"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000040418"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000040419"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000040420"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000040421"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000040422"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000040423"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000040424"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000040425"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000040426"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000040427"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000040428"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000040429"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000040430"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000040431"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000040432"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000040433"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000040434"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000040435"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000040436"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000040437"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000040438"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000040439"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000040440"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000040441"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000040442"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000040443"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000040444"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000040445"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000040446"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000040447"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000040448"), new Guid("a6000000-0000-0000-0000-000000000404"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 },
                    { new Guid("a7000000-0000-0000-0000-000000040501"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 1 },
                    { new Guid("a7000000-0000-0000-0000-000000040502"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 2 },
                    { new Guid("a7000000-0000-0000-0000-000000040503"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 3 },
                    { new Guid("a7000000-0000-0000-0000-000000040504"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 4 },
                    { new Guid("a7000000-0000-0000-0000-000000040505"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 5 },
                    { new Guid("a7000000-0000-0000-0000-000000040506"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 6 },
                    { new Guid("a7000000-0000-0000-0000-000000040507"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 7 },
                    { new Guid("a7000000-0000-0000-0000-000000040508"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 8 },
                    { new Guid("a7000000-0000-0000-0000-000000040509"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 9 },
                    { new Guid("a7000000-0000-0000-0000-000000040510"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 10 },
                    { new Guid("a7000000-0000-0000-0000-000000040511"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 11 },
                    { new Guid("a7000000-0000-0000-0000-000000040512"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 12 },
                    { new Guid("a7000000-0000-0000-0000-000000040513"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 13 },
                    { new Guid("a7000000-0000-0000-0000-000000040514"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 14 },
                    { new Guid("a7000000-0000-0000-0000-000000040515"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 15 },
                    { new Guid("a7000000-0000-0000-0000-000000040516"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 16 },
                    { new Guid("a7000000-0000-0000-0000-000000040517"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 17 },
                    { new Guid("a7000000-0000-0000-0000-000000040518"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 18 },
                    { new Guid("a7000000-0000-0000-0000-000000040519"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 19 },
                    { new Guid("a7000000-0000-0000-0000-000000040520"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 20 },
                    { new Guid("a7000000-0000-0000-0000-000000040521"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 21 },
                    { new Guid("a7000000-0000-0000-0000-000000040522"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 22 },
                    { new Guid("a7000000-0000-0000-0000-000000040523"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 23 },
                    { new Guid("a7000000-0000-0000-0000-000000040524"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 24 },
                    { new Guid("a7000000-0000-0000-0000-000000040525"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 25 },
                    { new Guid("a7000000-0000-0000-0000-000000040526"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 26 },
                    { new Guid("a7000000-0000-0000-0000-000000040527"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 27 },
                    { new Guid("a7000000-0000-0000-0000-000000040528"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 28 },
                    { new Guid("a7000000-0000-0000-0000-000000040529"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 29 },
                    { new Guid("a7000000-0000-0000-0000-000000040530"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 30 },
                    { new Guid("a7000000-0000-0000-0000-000000040531"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 31 },
                    { new Guid("a7000000-0000-0000-0000-000000040532"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 32 },
                    { new Guid("a7000000-0000-0000-0000-000000040533"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 33 },
                    { new Guid("a7000000-0000-0000-0000-000000040534"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 34 },
                    { new Guid("a7000000-0000-0000-0000-000000040535"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 35 },
                    { new Guid("a7000000-0000-0000-0000-000000040536"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 36 },
                    { new Guid("a7000000-0000-0000-0000-000000040537"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 37 },
                    { new Guid("a7000000-0000-0000-0000-000000040538"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 38 },
                    { new Guid("a7000000-0000-0000-0000-000000040539"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 39 },
                    { new Guid("a7000000-0000-0000-0000-000000040540"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 40 },
                    { new Guid("a7000000-0000-0000-0000-000000040541"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 41 },
                    { new Guid("a7000000-0000-0000-0000-000000040542"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 42 },
                    { new Guid("a7000000-0000-0000-0000-000000040543"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 43 },
                    { new Guid("a7000000-0000-0000-0000-000000040544"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 44 },
                    { new Guid("a7000000-0000-0000-0000-000000040545"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 45 },
                    { new Guid("a7000000-0000-0000-0000-000000040546"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 46 },
                    { new Guid("a7000000-0000-0000-0000-000000040547"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, 47 },
                    { new Guid("a7000000-0000-0000-0000-000000040548"), new Guid("a6000000-0000-0000-0000-000000000405"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), true, 48 }
                });

            migrationBuilder.InsertData(
                table: "StaffMembers",
                columns: new[] { "UserId", "EmployeeCode", "HomeStationId", "IsActive", "Role", "TicketWindowId" },
                values: new object[,]
                {
                    { new Guid("b0000000-0000-0000-0000-000000000001"), "CASH001", new Guid("a1000000-0000-0000-0000-000000000001"), true, 1, new Guid("a8000000-0000-0000-0000-000000000101") },
                    { new Guid("b0000000-0000-0000-0000-000000000002"), "CASH002", new Guid("a1000000-0000-0000-0000-000000000003"), true, 1, new Guid("a8000000-0000-0000-0000-000000000301") }
                });

            migrationBuilder.CreateIndex(
                name: "IX_Bookings_BookerId",
                table: "Bookings",
                column: "BookerId");

            migrationBuilder.CreateIndex(
                name: "IX_Bookings_BookerUserId_IdempotencyKey",
                table: "Bookings",
                columns: new[] { "BookerUserId", "IdempotencyKey" },
                unique: true,
                filter: "[IdempotencyKey] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Bookings_Reference",
                table: "Bookings",
                column: "Reference",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Bookings_TrainRunId",
                table: "Bookings",
                column: "TrainRunId");

            migrationBuilder.CreateIndex(
                name: "IX_Carriages_TrainId",
                table: "Carriages",
                column: "TrainId");

            migrationBuilder.CreateIndex(
                name: "IX_CashierShifts_CashierUserId_TicketWindowId_ClosedAtUtc",
                table: "CashierShifts",
                columns: new[] { "CashierUserId", "TicketWindowId", "ClosedAtUtc" });

            migrationBuilder.CreateIndex(
                name: "IX_CashierShifts_StationId",
                table: "CashierShifts",
                column: "StationId");

            migrationBuilder.CreateIndex(
                name: "IX_CashierShifts_TicketWindowId",
                table: "CashierShifts",
                column: "TicketWindowId");

            migrationBuilder.CreateIndex(
                name: "IX_CashierTransactions_CashierUserId",
                table: "CashierTransactions",
                column: "CashierUserId");

            migrationBuilder.CreateIndex(
                name: "IX_CashierTransactions_ShiftId",
                table: "CashierTransactions",
                column: "ShiftId");

            migrationBuilder.CreateIndex(
                name: "IX_Complaints_UserId",
                table: "Complaints",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_ConductorAssignments_CarriageId",
                table: "ConductorAssignments",
                column: "CarriageId");

            migrationBuilder.CreateIndex(
                name: "IX_ConductorAssignments_TrainRunId_CarriageId",
                table: "ConductorAssignments",
                columns: new[] { "TrainRunId", "CarriageId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ConductorAssignments_TrainRunId_StaffUserId",
                table: "ConductorAssignments",
                columns: new[] { "TrainRunId", "StaffUserId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ConductorIncidentNotes_StaffUserId",
                table: "ConductorIncidentNotes",
                column: "StaffUserId");

            migrationBuilder.CreateIndex(
                name: "IX_ConductorIncidentNotes_TicketId",
                table: "ConductorIncidentNotes",
                column: "TicketId");

            migrationBuilder.CreateIndex(
                name: "IX_ConductorIncidentNotes_TrainRunId",
                table: "ConductorIncidentNotes",
                column: "TrainRunId");

            migrationBuilder.CreateIndex(
                name: "IX_Fines_TicketId",
                table: "Fines",
                column: "TicketId");

            migrationBuilder.CreateIndex(
                name: "IX_Fines_UserId",
                table: "Fines",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_UserId",
                table: "Notifications",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_RefreshTokens_UserId",
                table: "RefreshTokens",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_RewardRedemptions_RewardId",
                table: "RewardRedemptions",
                column: "RewardId");

            migrationBuilder.CreateIndex(
                name: "IX_RoleClaims_RoleId",
                table: "RoleClaims",
                column: "RoleId");

            migrationBuilder.CreateIndex(
                name: "RoleNameIndex",
                table: "Roles",
                column: "NormalizedName",
                unique: true,
                filter: "[NormalizedName] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_RouteStops_RouteId",
                table: "RouteStops",
                column: "RouteId");

            migrationBuilder.CreateIndex(
                name: "IX_RouteStops_StationId",
                table: "RouteStops",
                column: "StationId");

            migrationBuilder.CreateIndex(
                name: "IX_SavedPassengers_UserId",
                table: "SavedPassengers",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_SeatAlerts_TrainRunId",
                table: "SeatAlerts",
                column: "TrainRunId");

            migrationBuilder.CreateIndex(
                name: "IX_SeatAlerts_UserId_TrainRunId",
                table: "SeatAlerts",
                columns: new[] { "UserId", "TrainRunId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_SeatHolds_SeatId",
                table: "SeatHolds",
                column: "SeatId");

            migrationBuilder.CreateIndex(
                name: "IX_SeatHolds_TrainRunId",
                table: "SeatHolds",
                column: "TrainRunId");

            migrationBuilder.CreateIndex(
                name: "IX_Seats_CarriageId",
                table: "Seats",
                column: "CarriageId");

            migrationBuilder.CreateIndex(
                name: "IX_StaffMembers_EmployeeCode",
                table: "StaffMembers",
                column: "EmployeeCode",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_StaffMembers_HomeStationId",
                table: "StaffMembers",
                column: "HomeStationId");

            migrationBuilder.CreateIndex(
                name: "IX_StaffMembers_TicketWindowId",
                table: "StaffMembers",
                column: "TicketWindowId");

            migrationBuilder.CreateIndex(
                name: "IX_SupportConversations_UserId",
                table: "SupportConversations",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_SupportMessages_ConversationId",
                table: "SupportMessages",
                column: "ConversationId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_BookingId",
                table: "Tickets",
                column: "BookingId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_FromRouteStopId",
                table: "Tickets",
                column: "FromRouteStopId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_SavedPassengerId",
                table: "Tickets",
                column: "SavedPassengerId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_SeatId",
                table: "Tickets",
                column: "SeatId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_ToRouteStopId",
                table: "Tickets",
                column: "ToRouteStopId");

            migrationBuilder.CreateIndex(
                name: "IX_Tickets_TrainRunId",
                table: "Tickets",
                column: "TrainRunId");

            migrationBuilder.CreateIndex(
                name: "IX_TicketScanLogs_TicketId",
                table: "TicketScanLogs",
                column: "TicketId");

            migrationBuilder.CreateIndex(
                name: "IX_TicketWindows_StationId",
                table: "TicketWindows",
                column: "StationId");

            migrationBuilder.CreateIndex(
                name: "IX_TrainRuns_TrainScheduleId_TravelDate",
                table: "TrainRuns",
                columns: new[] { "TrainScheduleId", "TravelDate" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TrainRuns_TravelDate",
                table: "TrainRuns",
                column: "TravelDate");

            migrationBuilder.CreateIndex(
                name: "IX_TrainRunStops_RouteStopId",
                table: "TrainRunStops",
                column: "RouteStopId");

            migrationBuilder.CreateIndex(
                name: "IX_TrainRunStops_TrainRunId_RouteStopId",
                table: "TrainRunStops",
                columns: new[] { "TrainRunId", "RouteStopId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TrainSchedules_RouteId",
                table: "TrainSchedules",
                column: "RouteId");

            migrationBuilder.CreateIndex(
                name: "IX_TrainSchedules_TrainId",
                table: "TrainSchedules",
                column: "TrainId");

            migrationBuilder.CreateIndex(
                name: "IX_TripRatings_TicketId",
                table: "TripRatings",
                column: "TicketId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_UserClaims_UserId",
                table: "UserClaims",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_UserLogins_UserId",
                table: "UserLogins",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_UserRoles_RoleId",
                table: "UserRoles",
                column: "RoleId");

            migrationBuilder.CreateIndex(
                name: "EmailIndex",
                table: "Users",
                column: "NormalizedEmail");

            migrationBuilder.CreateIndex(
                name: "IX_Users_LoyaltyUserId",
                table: "Users",
                column: "LoyaltyUserId");

            migrationBuilder.CreateIndex(
                name: "IX_Users_ReferralCode",
                table: "Users",
                column: "ReferralCode",
                unique: true,
                filter: "[ReferralCode] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Users_ReferredByUserId",
                table: "Users",
                column: "ReferredByUserId");

            migrationBuilder.CreateIndex(
                name: "UserNameIndex",
                table: "Users",
                column: "NormalizedUserName",
                unique: true,
                filter: "[NormalizedUserName] IS NOT NULL");

            migrationBuilder.AddForeignKey(
                name: "FK_Bookings_Users_BookerId",
                table: "Bookings",
                column: "BookerId",
                principalTable: "Users",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_CashierShifts_Users_CashierUserId",
                table: "CashierShifts",
                column: "CashierUserId",
                principalTable: "Users",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_CashierTransactions_Users_CashierUserId",
                table: "CashierTransactions",
                column: "CashierUserId",
                principalTable: "Users",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_Complaints_Users_UserId",
                table: "Complaints",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_ConductorIncidentNotes_Tickets_TicketId",
                table: "ConductorIncidentNotes",
                column: "TicketId",
                principalTable: "Tickets",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_ConductorIncidentNotes_Users_StaffUserId",
                table: "ConductorIncidentNotes",
                column: "StaffUserId",
                principalTable: "Users",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_Fines_Tickets_TicketId",
                table: "Fines",
                column: "TicketId",
                principalTable: "Tickets",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Fines_Users_UserId",
                table: "Fines",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_LoyaltyAccounts_Users_UserId",
                table: "LoyaltyAccounts",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_LoyaltyAccounts_Users_UserId",
                table: "LoyaltyAccounts");

            migrationBuilder.DropTable(
                name: "CashierTransactions");

            migrationBuilder.DropTable(
                name: "Complaints");

            migrationBuilder.DropTable(
                name: "ConductorAssignments");

            migrationBuilder.DropTable(
                name: "ConductorIncidentNotes");

            migrationBuilder.DropTable(
                name: "FareRules");

            migrationBuilder.DropTable(
                name: "Fines");

            migrationBuilder.DropTable(
                name: "Notifications");

            migrationBuilder.DropTable(
                name: "OtpCodes");

            migrationBuilder.DropTable(
                name: "PointTransactions");

            migrationBuilder.DropTable(
                name: "RefreshTokens");

            migrationBuilder.DropTable(
                name: "RewardRedemptions");

            migrationBuilder.DropTable(
                name: "RoleClaims");

            migrationBuilder.DropTable(
                name: "SeatAlerts");

            migrationBuilder.DropTable(
                name: "SeatHolds");

            migrationBuilder.DropTable(
                name: "StaffMembers");

            migrationBuilder.DropTable(
                name: "SupportMessages");

            migrationBuilder.DropTable(
                name: "TicketScanLogs");

            migrationBuilder.DropTable(
                name: "TrainRunStops");

            migrationBuilder.DropTable(
                name: "TripRatings");

            migrationBuilder.DropTable(
                name: "UserClaims");

            migrationBuilder.DropTable(
                name: "UserLogins");

            migrationBuilder.DropTable(
                name: "UserRoles");

            migrationBuilder.DropTable(
                name: "UserTokens");

            migrationBuilder.DropTable(
                name: "CashierShifts");

            migrationBuilder.DropTable(
                name: "Rewards");

            migrationBuilder.DropTable(
                name: "SupportConversations");

            migrationBuilder.DropTable(
                name: "Tickets");

            migrationBuilder.DropTable(
                name: "Roles");

            migrationBuilder.DropTable(
                name: "TicketWindows");

            migrationBuilder.DropTable(
                name: "Bookings");

            migrationBuilder.DropTable(
                name: "RouteStops");

            migrationBuilder.DropTable(
                name: "SavedPassengers");

            migrationBuilder.DropTable(
                name: "Seats");

            migrationBuilder.DropTable(
                name: "TrainRuns");

            migrationBuilder.DropTable(
                name: "Stations");

            migrationBuilder.DropTable(
                name: "Carriages");

            migrationBuilder.DropTable(
                name: "TrainSchedules");

            migrationBuilder.DropTable(
                name: "Routes");

            migrationBuilder.DropTable(
                name: "Trains");

            migrationBuilder.DropTable(
                name: "Users");

            migrationBuilder.DropTable(
                name: "LoyaltyAccounts");
        }
    }
}
