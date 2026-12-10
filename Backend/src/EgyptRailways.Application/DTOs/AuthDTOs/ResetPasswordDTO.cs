using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.AuthDTOs
{
    /// <summary>Contains information required to replace a forgotten password.</summary>
    public class ResetPasswordDTO
    {
        /// <summary>Gets or sets the account email address.</summary>
        [Required(ErrorMessage = "Email is required."), EmailAddress(ErrorMessage = "Invalid email address.")]
        public string Email { get; set; } = string.Empty;
        /// <summary>Gets or sets the 6-digit password-reset OTP.</summary>
        [Required(ErrorMessage = "OTP code is required.")]
        [RegularExpression(@"^\d{6}$", ErrorMessage = "OTP code must be a 6-digit number.")]
        [StringLength(6, MinimumLength = 6, ErrorMessage = "OTP code must be exactly 6 digits.")]
        public string OtpCode { get; set; } = string.Empty;
        /// <summary>Gets or sets the new password.</summary>
        [Required(ErrorMessage = "New password is required.")]
        [MinLength(6, ErrorMessage = "New password must be at least 6 characters long.")]
        public string NewPassword { get; set; } = string.Empty;
    }
}
