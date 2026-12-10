using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.AuthDTOs
{
    public class OtpDTO
    {
        /// <summary>Gets or sets the account email address.</summary>
        [Required(ErrorMessage = "Email is required."), EmailAddress(ErrorMessage = "Invalid email address.")]
        public string Email { get; set; } = string.Empty;
        /// <summary>Gets or sets the OTP code.</summary>
        [Required(ErrorMessage = "Code is required.")]
        [RegularExpression(@"^\d{6}$", ErrorMessage = "Code must be a 6-digit number.")]
        [StringLength(6, MinimumLength = 6, ErrorMessage = "Code must be exactly 6 digits.")]
        public string Code { get; set; } = string.Empty;
    }

    public class VerifyResetCodeDTO : OtpDTO
    {
        /// <summary>Gets or sets the new password.</summary>
        [Required(ErrorMessage = "New password is required.")]
        [MinLength(6, ErrorMessage = "New password must be at least 6 characters long.")]
        public string NewPassword { get; set; } = string.Empty;
    }
}
