using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.AuthDTOs
{
    /// <summary>Contains credentials submitted to authenticate a user.</summary>
    public class LoginDTO
    {
        /// <summary>Gets or sets the user's registered email address.</summary>
        [Required(ErrorMessage = "Email is required.")]
        [EmailAddress(ErrorMessage = "Invalid email address.")]
        public string Email { get; set; } = default!;
        /// <summary>Gets or sets the user's password.</summary>
        [Required(ErrorMessage = "Password is required.")]
        [MinLength(6, ErrorMessage = "Password must be at least 6 characters long.")]
        public string Password { get; set; } = default!;
    }
}
