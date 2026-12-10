using AutoMapper;
using EgyptRailways.Application.DTOs.AuthDTOs;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Settings;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;

namespace EgyptRailways.Application.Services
{
    public class TokenService
    {
        private readonly IUserRepository _userRepository;
        private readonly IRefreshTokenRepository _refreshTokenRepository;
        private readonly IUnitOfWork _unitOfWork;
        private readonly JwtSettings _jwt;
        private readonly IMapper _mapper;

        public TokenService(
            IOptions<JwtSettings> jwt,
            IUserRepository userRepository,
            IRefreshTokenRepository refreshTokenRepository,
            IUnitOfWork unitOfWork,
            IMapper mapper)
        {
            _jwt = jwt.Value;
            _userRepository = userRepository;
            _refreshTokenRepository = refreshTokenRepository;
            _unitOfWork = unitOfWork;
            _mapper = mapper;
        }

        public async Task<string> CreateTokenAsync(User user)
        {
            var roles = await _userRepository.GetRolesAsync(user);
            var claims = new List<Claim>
            {
                new(ClaimTypes.NameIdentifier, user.Id.ToString()),
                new(ClaimTypes.Name, user.UserName ?? string.Empty)
            };

            claims.AddRange(roles.Select(role => new Claim(ClaimTypes.Role, role)));

            var key = new SymmetricSecurityKey(Convert.FromBase64String(_jwt.Key));
            var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);
            var token = new JwtSecurityToken(
                issuer: _jwt.Issuer,
                audience: _jwt.Audience,
                claims: claims,
                expires: DateTime.UtcNow.AddMinutes(_jwt.DurationInMinutes),
                signingCredentials: credentials);

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        public async Task<TokenResponseDTO> CreateTokenPairAsync(User user)
        {
            var accessToken = await CreateTokenAsync(user);
            var refreshToken = Convert.ToBase64String(
                System.Security.Cryptography.RandomNumberGenerator.GetBytes(64));
            var now = DateTime.UtcNow;

            await _refreshTokenRepository.AddAsync(new RefreshToken
            {
                Token = refreshToken,
                Expires = now.AddDays(7),
                Created = now,
                UserId = user.Id
            });

            await _unitOfWork.SaveChangesAsync();

            return _mapper.Map<TokenResponseDTO>(new TokenPairData(accessToken, refreshToken));
        }
    }

    internal sealed record TokenPairData(string AccessToken, string RefreshToken);
}
