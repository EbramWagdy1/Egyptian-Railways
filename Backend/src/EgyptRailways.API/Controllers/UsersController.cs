using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers
{
    /// <summary>Exposes authenticated user lookup operations.</summary>
    [ApiController]
    [Route("api/users")]
    public class UsersController : ControllerBase
    {
        private readonly UserService _userService;
        private readonly IMapper _mapper;

        public UsersController(UserService userService, IMapper mapper)
        {
            _userService = userService;
            _mapper = mapper;
        }

        /// <summary>Get a user by username.</summary>
        /// <remarks>Get user details by unique username. Only <c>Authorized users</c> can access this endpoint.</remarks>
        /// <param name="userName">The unique username used to locate the user.</param>
        /// <returns>The matching user details, or a 404 response when no user exists.</returns>
        /// <response code="200">User details retrieved successfully.</response>
        /// <response code="401">The caller is not authenticated.</response>
        /// <response code="404">User not found.</response>
        [HttpGet("get-by-username/{userName}")]
        [Authorize]
        [ProducesResponseType(typeof(ApiResponse<UserDTO>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> GetUserByUserName(string userName)
        {
            var user = await _userService.GetByUserNameAsync(userName);
            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });
            return Ok(new ApiResponse<UserDTO>{ Data = _mapper.Map<UserDTO>(user), Message = "User details retrieved successfully" });
        }

        /// <summary>Get a user by email.</summary>
        /// <remarks>Get user details by registered email address. Only <c>Authorized users</c> can access this endpoint.</remarks>
        /// <param name="email">The registered email address used to locate the user.</param>
        /// <returns>The matching user details, or a 404 response when no user exists.</returns>
        /// <response code="200">User details retrieved successfully.</response>
        /// <response code="401">The caller is not authenticated.</response>
        /// <response code="404">User not found.</response>
        [HttpGet("get-by-email/{email}")]
        [Authorize]
        [ProducesResponseType(typeof(ApiResponse<UserDTO>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> GetUserByEmail(string email)
        {
            var user = await _userService.GetByEmailAsync(email);
            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });
            return Ok(new ApiResponse<UserDTO> { Data = _mapper.Map<UserDTO>(user), Message = "User details retrieved successfully" });
        }

        /// <summary>Get a user by phone number.</summary>
        /// <remarks>Get user details by registered phone number. Only <c>Authorized users</c> can access this endpoint.</remarks>
        /// <param name="phoneNumber">The registered phone number used to locate the user.</param>
        /// <returns>The matching user details, or a 404 response when no user exists.</returns>
        /// <response code="200">User details retrieved successfully.</response>
        /// <response code="401">The caller is not authenticated.</response>
        /// <response code="404">User not found.</response>
        [HttpGet("get-by-phone/{phoneNumber}")]
        [Authorize]
        [ProducesResponseType(typeof(ApiResponse<UserDTO>), StatusCodes.Status200OK)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
        public async Task<IActionResult> GetUserByPhoneNumber(string phoneNumber)
        {
            var user = await _userService.GetByPhoneNumberAsync(phoneNumber);
            if (user == null)
                return NotFound(new ApiErrorResponse { Message = "User not found" });
            return Ok(new ApiResponse<UserDTO> { Data = _mapper.Map<UserDTO>(user), Message = "User details retrieved successfully" });
        }

    }
}
