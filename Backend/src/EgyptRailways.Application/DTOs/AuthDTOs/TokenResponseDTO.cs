namespace EgyptRailways.Application.DTOs.AuthDTOs
{
    /// <summary>Returns authentication tokens created for a logged-in user.</summary>
    public class TokenResponseDTO
    {
        /// <summary>Gets or sets the short-lived access token.</summary>
        public string AccessToken { get; set; } = default!;
        /// <summary>Gets or sets the refresh token used to renew an access token.</summary>
        public string RefreshToken { get; set; } = default!;
    }
}
