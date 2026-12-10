using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs
{
    /// <summary>Describes an email message sent by the application.</summary>
    public class EmailRequestDTO
    {
        /// <summary>Gets or sets the recipient email address.</summary>
        [Required(ErrorMessage = "Recipient email is required.")]
        [EmailAddress(ErrorMessage = "Invalid email address.")]
        public string ToEmail { get; set; } = string.Empty;
        /// <summary>Gets or sets the email subject.</summary>
        [Required(ErrorMessage = "Subject is required.")]
        [StringLength(100, ErrorMessage = "Subject cannot exceed 100 characters.")]
        public string Subject { get; set; } = string.Empty;
        /// <summary>Gets or sets the email body content.</summary>
        [Required(ErrorMessage = "Body is required.")]
        public string Body { get; set; } = string.Empty;
        /// <summary>Gets or sets whether the body uses HTML formatting.</summary>
        public bool IsHtml { get; set; } = true;
    }
}
