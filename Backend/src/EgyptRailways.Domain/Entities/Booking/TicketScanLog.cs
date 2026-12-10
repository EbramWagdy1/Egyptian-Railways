using EgyptRailways.Domain.Common;

namespace EgyptRailways.Domain.Entities.Booking
{
    /// <summary>Records every ticket activation or boarding scan performed by staff.</summary>
    /// <remarks>Retains the raw code, scan source, station, purpose, and final validation result for audit purposes.</remarks>
    public class TicketScanLog : Entity
    {
        public Guid? TicketId { get; set; }
        public string? RawCode { get; set; }                    // max 200 chars
        public Guid? TrainRunId { get; set; }
        public Guid StaffUserId { get; set; }
        public Guid? StationId { get; set; }
        public ScanPurpose Purpose { get; set; }
        public ScanResult Result { get; set; }
        public ScanSource Source { get; set; }

        public Ticket? Ticket { get; set; }
    }
}
