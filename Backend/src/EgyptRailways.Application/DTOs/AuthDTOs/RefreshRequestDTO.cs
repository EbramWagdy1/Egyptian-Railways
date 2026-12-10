using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.AuthDTOs
{
    /// <summary>Contains the refresh token used to request a new authentication token pair.</summary>
    public class RefreshRequestDTO
    {
        /// <summary>Gets or sets the active refresh token.</summary>
        [Required(ErrorMessage = "Refresh token is required.")]
        public string RefreshToken { get; set; }
    }
}
