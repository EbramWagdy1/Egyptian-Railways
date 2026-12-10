public enum PassengerType { Egyptian = 1, Foreigner = 2 }
public enum UserRole { Passenger = 1, Cashier = 2, Conductor = 3, Administrator = 4 }
public enum OtpPurpose { SignupVerification = 1, PasswordReset = 2 }
public enum Relationship { Self = 0, Family = 1, Friend = 2, Other = 3 }
public enum StaffRole { Cashier = 1, Conductor = 2, Administrator = 3 }

public enum CarriageClass { Economy = 1, AirConditioned = 2, Vip = 3 }
public enum TicketCategory { Standard = 1, Discounted = 2 }

public enum TrainRunStatus { Scheduled = 1, InProgress = 2, Completed = 3, Cancelled = 4 }

public enum BookingStatus { Confirmed = 1, Cancelled = 2, Completed = 3 }
public enum BookingChannel { MobileApp = 1, Counter = 2 }

public enum TicketStatus { PendingActivation = 1, Activated = 2, Completed = 3, Cancelled = 4, AutoCancelled = 5 }
public enum CancellationReason { UserRequested = 1, NotActivatedInTime = 2, Admin = 3 }

public enum FineReason { NotActivatedBeforeDeparture = 1, NoTicketOnBoard = 2 }

public enum ScanPurpose { Activation = 1, BoardingCheck = 2 }
public enum ScanSource { QrCamera = 1, ManualEntry = 2 }
public enum ScanResult
{
    Success = 1,
    AlreadyActivated = 2,
    InvalidCode = 3,
    NotForThisTrain = 4,
    WrongCarriage = 5,
    NotActivated = 6,
    Cancelled = 7,
    Expired = 8,
    FineDue = 9,
    AlreadyChecked = 10,
    IdentityMismatch = 11,
    ReadyForActivation = 12,
    IdentityNotVerified = 13
}

public enum LoyaltyTier { Silver = 1, Gold = 2, Platinum = 3 }
public enum PointReason { CompletedTrip = 1, TripRating = 2, ReferFriend = 3, RewardRedemption = 4, Adjustment = 5 }
public enum RewardType { SeatSelection = 1, EarlyBooking = 2 }

public enum NotificationType
{
    BookingConfirmed = 1,
    ActivationReminder = 2,
    TripReminder = 3,
    TicketAutoCancelled = 4,
    PlatformChanged = 5,
    TripCancelled = 6,
    RewardEarned = 7,
    StationNews = 8,
    SeatAvailable = 9,
    RewardExpired = 10
}

public enum ComplaintType { Complaint = 1, Suggestion = 2 }
public enum ComplaintStatus { Submitted = 1, UnderReview = 2, Resolved = 3, Rejected = 4 }
public enum SupportChannel { Chatbot = 1, LiveAgent = 2 }
public enum SupportStatus { Open = 1, Closed = 2 }
public enum MessageSender { Passenger = 1, Bot = 2, Agent = 3 }

[Flags]
public enum WeekDays
{
    None = 0,
    Sunday = 1,
    Monday = 2,
    Tuesday = 4,
    Wednesday = 8,
    Thursday = 16,
    Friday = 32,
    Saturday = 64
}

[Flags]
public enum RatingTags
{
    None = 0,
    ComfortableSeats = 1,
    OnTime = 2,
    CarriageCleanliness = 4,
    StaffBehaviour = 8,
    EasyBooking = 16,
    AirConditioning = 32
}