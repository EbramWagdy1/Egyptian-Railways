using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Application.DTOs.AuthDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EgyptRailways.API.Controllers
{
    /// <summary>Exposes authentication, registration, email confirmation, and password-reset operations.</summary>
    /// <remarks>Endpoints delegate authentication and persistence operations to application services.</remarks>
    [ApiController]
    [Route("api/auth")]
    public class AuthController : ControllerBase
    {
        private readonly IMapper _mapper;
        private readonly AuthService _authService;
        private readonly UserService _userService;

        public AuthController(
            IMapper mapper,
            AuthService authService,
            UserService userService)
        {
            _mapper = mapper;
            _authService = authService;
            _userService = userService;
        }

        /// <summary>Register a new user.</summary>
        /// <remarks>Creates a passenger account and sends a 6-digit email-confirmation code.</remarks>
        /// <param name="dto">The profile and credentials to use for the new account.</param>
        /// <returns>The new user profile, or a 400 response if registration fails.</returns>
        /// <response code="200">User registered successfully.</response>
        /// <response code="400">User registration failed.</response>
        [HttpPost("register")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<UserDTO>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        public async Task<IActionResult> Register(CreatedUserDTO dto)
        {
            var user = await _authService.RegisterUserAsync(dto);
            if (user == null)
                return BadRequest(new ApiErrorResponse { Message = "Passenger registration failed." });

            await _authService.SendSignupOtpAsync(user);

            UserDTO userDTO = _mapper.Map<UserDTO>(user);
            return Ok(new ApiResponse<UserDTO>
            {
                Data = userDTO,
                Message = "User registered successfully. A 6-digit verification code was sent to your email."
            });
        }

        /// <summary>Login a user.</summary>
        /// <remarks>Validates the supplied email and password and issues a short-lived access token plus refresh token.</remarks>
        /// <param name="dto">The user's email and password.</param>
        /// <returns>A token pair and user profile, or a 401 response for invalid credentials.</returns>
        /// <response code="200">Login successful.</response>
        /// <response code="401">Invalid email or password.</response>
        [HttpPost("login")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<object>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> LoginAsync(LoginDTO dto)
        {
            var user = await _authService.AuthenticateAsync(dto);
            if (user == null)
                return Unauthorized(new ApiErrorResponse { Message = "Invalid email or password" });

            var tokens = await _authService.CreateTokenPairAsync(user);
            var userDto = _mapper.Map<UserDTO>(user);

            return Ok(new ApiResponse<object>
            {
                Data = new
                {
                    token = tokens.AccessToken,
                    refreshToken = tokens.RefreshToken,
                    user = userDto
                },
                Message = "Login successful"
            });
        }

        /// <summary>Refresh a user's token.</summary>
        /// <remarks>Revokes the supplied refresh token and replaces it with a new token pair when it is active and unexpired.</remarks>
        /// <param name="dto">The active refresh token to exchange.</param>
        /// <returns>A new access token and refresh token, or an error response for an invalid token.</returns>
        /// <response code="200">Refresh token refreshed successfully.</response>
        /// <response code="400">Refresh token is required.</response>
        /// <response code="401">Invalid refresh token.</response>
        [HttpPost("refresh")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<TokenResponseDTO>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> Refresh(RefreshRequestDTO dto)
        {
            if (string.IsNullOrEmpty(dto?.RefreshToken))
                return BadRequest(new ApiErrorResponse { Message = "Refresh token is required" });

            var tokens = await _authService.RefreshTokenAsync(dto.RefreshToken);
            if (tokens == null)
                return Unauthorized(new ApiErrorResponse { Message = "Invalid refresh token" });

            return Ok(new ApiResponse<TokenResponseDTO>
            {
                Data = new TokenResponseDTO { AccessToken = tokens.AccessToken, RefreshToken = tokens.RefreshToken },
                Message = "Token refreshed successfully"
            });
        }

        /// <summary>Confirm a user's email with a 6-digit OTP.</summary>
        /// <remarks>Marks the matching Identity account email as confirmed when the code is valid.</remarks>
        /// <param name="dto">The email address and 6-digit verification code.</param>
        /// <param name="cancellationToken">The token used to cancel request processing.</param>
        /// <returns>A success response, or an error describing an invalid token or unknown user.</returns>
        /// <response code="200">Email confirmed successfully.</response>
        /// <response code="400">Invalid email confirmation.</response>
        /// <response code="404">User not found.</response>
        [HttpPost("confirm-email")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ConfirmEmail(OtpDTO dto, CancellationToken cancellationToken)
        {
            var user = await _userService.GetByEmailAsync(dto.Email);

            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });

            var result = await _authService.VerifySignupOtpAsync(dto.Email, dto.Code, cancellationToken);

            if (!result)
                return BadRequest(new ApiErrorResponse { Message = "Invalid or expired verification code" });

            return Ok(new ApiResponse<string> { Data = user.Email ?? dto.Email, Message = "Email confirmed successfully" });
        }

        /// <summary>Resend the 6-digit signup verification code.</summary>
        /// <remarks>Generates a new verification code for the specified email address and sends it by email.</remarks>
        /// <param name="email">The account email address for which a new verification code should be generated.</param>
        /// <returns>A generic success response and, for known accounts, sends a new verification code by email.</returns>
        /// <response code="200">Verification code resent successfully.</response>
        /// <response code="404">User not found.</response>
        [HttpPost("resend-confirmation-code")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ResendConfirmationCode(string email)
        {
            var user = await _userService.GetByEmailAsync(email);
            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });

            await _authService.SendSignupOtpAsync(user);
            return Ok(new ApiResponse<string>
            {
                Data = string.Empty,
                Message = "A new 6-digit verification code was sent."
            });
        }

        /// <summary>Initiate a password reset request.</summary>
        /// <remarks>Returns a generic success response for unknown emails to avoid revealing account existence.</remarks>
        /// <param name="email">The account email address for which a reset link should be generated.</param>
        /// <returns>A generic success response and, for known accounts, sends a reset link by email.</returns>
        /// <response code="200">Reset link sent successfully.</response>
        /// <response code="401">The caller is not authenticated.</response>
        [HttpPost("forgot-password")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> ForgotPassword(string email)
        {
            var user = await _userService.GetByEmailAsync(email);

            if (user == null)
                return Ok(new ApiResponse<object> { Data = string.Empty, Message = "If the email exists, a reset link has been sent." }); // don't expose users

            await _authService.SendPasswordResetOtpAsync(email);

            return Ok(new ApiResponse<string> { Data = string.Empty, Message = "If the email exists, a 6-digit reset code was sent." });
        }

        /// <summary>Verify a 6-digit password-reset code.</summary>
        /// <remarks>Checks the validity of a previously issued reset code for the specified email address.</remarks>
        /// <param name="dto">The account email and reset code to verify.</param>
        /// <returns>A success response, or an error for an unknown user or invalid reset code.</returns>
        [HttpPost("verify-reset-code")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        public async Task<IActionResult> VerifyResetCode(OtpDTO dto)
        {
            var valid = await _authService.VerifyPasswordResetOtpAsync(dto.Email, dto.Code);
            if (!valid)
                return BadRequest(new ApiErrorResponse { Message = "Invalid or expired reset code" });

            return Ok(new ApiResponse<string> { Data = string.Empty, Message = "Reset code verified" });
        }

        /// <summary>Resend the 6-digit password-reset code.</summary>
        /// <remarks>Generates a new reset code for the specified email address and sends it by email.</remarks>
        /// <param name="email">The account email address for which a new reset code should be generated.</param>
        /// <returns>A generic success response and, for known accounts, sends a new reset code by email.</returns>
        /// <response code="200">Reset code resent successfully.</response>
        [HttpPost("resend-reset-code")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        public async Task<IActionResult> ResendResetCode(string email)
        {
            await _authService.SendPasswordResetOtpAsync(email);
            return Ok(new ApiResponse<string>
            {
                Data = string.Empty,
                Message = "If the email exists, a new 6-digit reset code was sent."
            });
        }

        /// <summary>Reset a user's password.</summary>
        /// <remarks>Uses a previously issued 6-digit reset code and applies the requested new password.</remarks>
        /// <param name="dto">The account email, reset token, and replacement password.</param>
        /// <returns>A success response, or an error for an unknown user or invalid reset request.</returns>
        /// <response code="200">Password reset successful.</response>
        /// <response code="400">Password reset failed.</response>
        /// <response code="404">User not found.</response>
        [HttpPost("reset-password")]
        [AllowAnonymous]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ResetPassword(ResetPasswordDTO dto)
        {
            var user = await _userService.GetByEmailAsync(dto.Email);

            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });

            var result = await _authService
                .ResetPasswordAsync(dto.Email, dto.OtpCode, dto.NewPassword);

            if (!result)
                return BadRequest(new ApiErrorResponse { Message = "Password reset failed" });

            return Ok(new ApiResponse<string> { Data = string.Empty, Message = "Password reset successful" });
        }

        /// <summary>Logout the current user.</summary>
        /// <remarks>Only <c>Authorized users</c> can logout.</remarks>
        /// <returns>A success response after revoking all active refresh tokens for the current user.</returns>
        /// <response code="200">Logged out successfully.</response>
        /// <response code="401">User not found.</response>
        [Authorize]
        [HttpPost("logout")]
        [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> Logout()
        {
            var userIdValue = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (!Guid.TryParse(userIdValue, out var userId))
                return Unauthorized(new ApiErrorResponse { Message = "User not found" });

            await _authService.LogoutAsync(userId);

            return Ok(new ApiResponse<string> { Data = string.Empty, Message = "Logged out successfully" });
        }
    }
}
