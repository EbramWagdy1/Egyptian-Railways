using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Application.DTOs.AuthDTOs;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using System.Security.Cryptography;
using System.Text;

namespace EgyptRailways.Application.Services
{
    public class AuthService
    {
        private readonly IMapper _mapper;
        private readonly IUserRepository _userRepository;
        private readonly IRefreshTokenRepository _refreshTokenRepository;
        private readonly IUnitOfWork _unitOfWork;
        private readonly AppDbContext _db;
        private readonly TokenService _tokenService;
        private readonly EmailService _emailService;
        private const int OtpLifetimeMinutes = 10;
        private const int MaxOtpAttempts = 5;

        public AuthService(
            IMapper mapper,
            IUserRepository userRepository,
            IRefreshTokenRepository refreshTokenRepository,
            IUnitOfWork unitOfWork,
            AppDbContext db,
            TokenService tokenService,
            EmailService emailService)
        {
            _mapper = mapper;
            _userRepository = userRepository;
            _refreshTokenRepository = refreshTokenRepository;
            _unitOfWork = unitOfWork;
            _db = db;
            _tokenService = tokenService;
            _emailService = emailService;
        }

        public async Task<User?> RegisterUserAsync(CreatedUserDTO dto)
        {
            if (await _userRepository.GetByEmailAsync(dto.Email) != null ||
                await _userRepository.GetByUserNameAsync(dto.UserName) != null ||
                await _userRepository.GetByPhoneNumberAsync(dto.PhoneNumber) != null)
            {
                return null;
            }

            User? inviter = null;
            if (!string.IsNullOrWhiteSpace(dto.ReferralCode))
            {
                inviter = await _userRepository.GetByReferralCodeAsync(dto.ReferralCode.Trim().ToUpperInvariant());
                if (inviter == null)
                    return null;
            }

            var user = _mapper.Map<User>(dto);
            user.ReferredByUserId = inviter?.Id;
            var createdUser = await _userRepository.CreateAsync(user, dto.Password);
            if (createdUser == null)
            {
                return null;
            }

            if (!await _userRepository.AddToRoleAsync(createdUser, UserRole.Passenger.ToString()))
            {
                await _userRepository.DeleteAsync(createdUser.Id);
                return null;
            }

            return createdUser;
        }

        public async Task<User?> AuthenticateAsync(LoginDTO dto)
        {
            var user = await _userRepository.GetByEmailAsync(dto.Email);
            if (user == null ||
                !user.IsActive ||
                !await _userRepository.CheckPasswordAsync(user, dto.Password))
            {
                return null;
            }

            return user;
        }

        public async Task<string> GenerateEmailConfirmationTokenAsync(User user)
        {
            return await _userRepository.GenerateEmailConfirmationTokenAsync(user);
        }

        public async Task SendSignupOtpAsync(User user)
        {
            await SendOtpAsync(user, OtpPurpose.SignupVerification);
        }

        public async Task SendPasswordResetOtpAsync(string email)
        {
            var user = await _userRepository.GetByEmailAsync(email);
            if (user != null)
                await SendOtpAsync(user, OtpPurpose.PasswordReset);
        }

        private async Task SendOtpAsync(User user, OtpPurpose purpose)
        {
            var destination = user.Email!;
            var now = DateTime.UtcNow;

            var existing = await _unitOfWork.OtpCodes.FindAsync(code =>
                code.Destination == destination &&
                code.Purpose == purpose &&
                code.ConsumedAtUtc == null);

            foreach (var code in existing)
            {
                code.ConsumedAtUtc = now;
                _unitOfWork.OtpCodes.Update(code);
            }

            var otp = RandomNumberGenerator.GetInt32(100000, 1000000).ToString("D6");
            await _unitOfWork.OtpCodes.AddAsync(new OtpCode
            {
                UserId = user.Id,
                Destination = destination,
                Purpose = purpose,
                CodeHash = HashOtp(otp),
                ExpiresAtUtc = now.AddMinutes(OtpLifetimeMinutes),
                Attempts = 0
            });
            await _unitOfWork.SaveChangesAsync();

            var subject = purpose == OtpPurpose.SignupVerification
                ? "Verify your email"
                : "Reset your password";
            var heading = purpose == OtpPurpose.SignupVerification
                ? "Email verification code"
                : "Password reset code";
            var body = $"Use this 6-digit code to { (purpose == OtpPurpose.SignupVerification ? "verify your email address" : "reset your password") }. The code expires in {OtpLifetimeMinutes} minutes.";

            await _emailService.SendEmailAsync(new EmailRequestDTO
            {
                ToEmail = destination,
                Subject = subject,
                Body = EmailService.CreateOtpEmailBody(heading, body, otp),
                IsHtml = true
            });
        }

        public async Task<bool> VerifySignupOtpAsync(
            string email,
            string code,
            CancellationToken cancellationToken = default)
        {
            await using var transaction = await _db.Database.BeginTransactionAsync(cancellationToken);
            var user = await _userRepository.GetByEmailAsync(email);
            if (user == null)
                return false;

            var otp = await ValidateOtpAsync(
                email,
                code,
                OtpPurpose.SignupVerification,
                cancellationToken: cancellationToken);
            if (!otp)
            {
                await transaction.CommitAsync(cancellationToken);
                return false;
            }

            user.EmailConfirmed = true;
            if (await _userRepository.UpdateAsync(user) == null)
            {
                await transaction.RollbackAsync(cancellationToken);
                return false;
            }

            if (user.ReferredByUserId is Guid inviterUserId)
                await AwardReferralPointsAsync(inviterUserId, user.Id, cancellationToken);

            await transaction.CommitAsync(cancellationToken);
            return true;
        }

        private async Task AwardReferralPointsAsync(
            Guid inviterUserId,
            Guid inviteeUserId,
            CancellationToken cancellationToken)
        {
            var referenceId = inviteeUserId.ToString("N");
            var alreadyAwarded = await _db.PointTransactions.AnyAsync(transaction =>
                transaction.UserId == inviterUserId &&
                transaction.Reason == PointReason.ReferFriend &&
                transaction.ReferenceId == referenceId,
                cancellationToken);
            if (alreadyAwarded)
                return;

            var account = await _db.LoyaltyAccounts.SingleOrDefaultAsync(
                item => item.UserId == inviterUserId,
                cancellationToken);
            if (account == null)
            {
                account = new LoyaltyAccount { UserId = inviterUserId };
                _db.LoyaltyAccounts.Add(account);
            }

            account.Points += 50;
            account.LifetimePoints += 50;
            account.UpdateTier();
            _db.PointTransactions.Add(new PointTransaction
            {
                UserId = inviterUserId,
                Points = 50,
                Reason = PointReason.ReferFriend,
                ReferenceId = referenceId
            });
            await _db.SaveChangesAsync(cancellationToken);
        }

        public async Task<string?> GeneratePasswordResetTokenAsync(string email)
        {
            var user = await _userRepository.GetByEmailAsync(email);
            if (user == null)
            {
                return null;
            }

            return await _userRepository.GeneratePasswordResetTokenAsync(user);
        }

        public async Task<bool> VerifyPasswordResetOtpAsync(string email, string code)
        {
            return await ValidateOtpAsync(email, code, OtpPurpose.PasswordReset, consume: false);
        }

        public async Task<bool> ResetPasswordAsync(string email, string code, string newPassword)
        {
            var user = await _userRepository.GetByEmailAsync(email);
            if (user == null)
                return false;

            if (!await ValidateOtpAsync(email, code, OtpPurpose.PasswordReset))
                return false;

            var passwordResult = await _userRepository.ResetPasswordAsync(
                user,
                await _userRepository.GeneratePasswordResetTokenAsync(user),
                newPassword);

            return passwordResult;
        }

        private async Task<bool> ValidateOtpAsync(
            string email,
            string code,
            OtpPurpose purpose,
            bool consume = true,
            CancellationToken cancellationToken = default)
        {
            if (!IsValidSixDigitCode(code))
                return false;

            var records = await _unitOfWork.OtpCodes.FindAsync(item =>
                item.Destination == email &&
                item.Purpose == purpose &&
                item.ConsumedAtUtc == null,
                cancellationToken);

            var active = records
                .OrderByDescending(item => item.ExpiresAtUtc)
                .FirstOrDefault();

            if (active == null)
                return false;

            if (active.ExpiresAtUtc <= DateTime.UtcNow)
                return false;

            if (active.Attempts >= MaxOtpAttempts)
                return false;

            if (active.CodeHash != HashOtp(code))
            {
                active.Attempts++;
                if (active.Attempts >= MaxOtpAttempts)
                    active.ConsumedAtUtc = DateTime.UtcNow;
                _unitOfWork.OtpCodes.Update(active);
                await _unitOfWork.SaveChangesAsync(cancellationToken);
                return false;
            }

            if (consume)
                active.ConsumedAtUtc = DateTime.UtcNow;
            _unitOfWork.OtpCodes.Update(active);
            await _unitOfWork.SaveChangesAsync(cancellationToken);
            return true;
        }

        private static bool IsValidSixDigitCode(string code) =>
            code.Length == 6 && code.All(char.IsDigit);

        private static string HashOtp(string code)
        {
            var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(code));
            return Convert.ToHexString(bytes);
        }

        public Task<string> CreateAccessTokenAsync(User user)
        {
            return _tokenService.CreateTokenAsync(user);
        }

        public Task<TokenResponseDTO> CreateTokenPairAsync(User user)
        {
            return _tokenService.CreateTokenPairAsync(user);
        }

        public async Task<TokenResponseDTO?> RefreshTokenAsync(string token)
        {
            var now = DateTime.UtcNow;
            var existingToken = await _refreshTokenRepository.GetActiveWithUserAsync(token, now);
            if (existingToken == null)
            {
                return null;
            }

            existingToken.Revoked = now;
            if (!existingToken.User.IsActive)
            {
                await _unitOfWork.SaveChangesAsync();
                return null;
            }

            var tokenPair = await _tokenService.CreateTokenPairAsync(existingToken.User);
            await _unitOfWork.SaveChangesAsync();
            return tokenPair;
        }

        public async Task<bool> LogoutAsync(Guid userId)
        {
            var activeTokens = await _refreshTokenRepository.GetActiveByUserAsync(userId, DateTime.UtcNow);
            if (activeTokens.Count == 0)
            {
                return true;
            }

            var now = DateTime.UtcNow;
            foreach (var token in activeTokens)
            {
                token.Revoked = now;
            }

            await _unitOfWork.SaveChangesAsync();
            return true;
        }
    }
}
