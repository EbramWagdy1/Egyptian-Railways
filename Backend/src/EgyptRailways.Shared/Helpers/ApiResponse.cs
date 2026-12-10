using System.ComponentModel;

namespace EgyptRailways.Shared.Helpers
{
    public class ApiResponse<TResult>
    {
        [DefaultValue(true)]
        public bool IsSuccess { get; set; } = true;
        public string Message { get; set; } = "Request successful.";
        public TResult Data { get; set; } = default!;
        [DefaultValue(null)]
        public List<string>? Errors { get; set; } = [];
        //public string TraceId { get; set; } = string.Empty;
    }

    public class ApiErrorResponse
    {
        [DefaultValue(false)]
        public bool IsSuccess { get; set; } = false;
        public string Message { get; set; } = "Operation failed.";
        public object? Data { get; set; }
        public List<string> Errors { get; set; } = [];
        //public string TraceId { get; set; } = string.Empty;
    }
}
