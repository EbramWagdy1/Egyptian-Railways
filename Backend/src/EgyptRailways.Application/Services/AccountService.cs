using System.Security.Cryptography;
using EgyptRailways.Application.DTOs.AccountDTOs;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Repositories;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public interface IAccountService
{
    Task<AccountSummaryDto> GetSummaryAsync(Guid userId, CancellationToken cancellationToken);
    Task<AccountProfileDto> UpdateProfileAsync(
        Guid userId,
        UpdateAccountProfileRequest request,
        CancellationToken cancellationToken);
    Task<ReferralCodeDto> GetReferralCodeAsync(Guid userId, CancellationToken cancellationToken);
    Task DeleteSavedPassengerAsync(Guid userId, Guid passengerId, CancellationToken cancellationToken);
    Task DeleteAccountAsync(Guid userId, DeleteAccountRequest request, CancellationToken cancellationToken);
}

public sealed class AccountService : IAccountService
{
    private const string ReferralAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private readonly AppDbContext _db;
    private readonly IUserRepository _userRepository;
    private readonly AuthService _authService;

    public AccountService(
        AppDbContext db,
        IUserRepository userRepository,
        AuthService authService)
    {
        _db = db;
        _userRepository = userRepository;
        _authService = authService;
    }

    public async Task<AccountSummaryDto> GetSummaryAsync(
        Guid userId,
        CancellationToken cancellationToken)
    {
        var summary = await (
            from user in _db.Users.AsNoTracking()
            where user.Id == userId
            join account in _db.LoyaltyAccounts.AsNoTracking()
                on user.Id equals account.UserId into accounts
            from account in accounts.DefaultIfEmpty()
            select new
            {
                user.FullName,
                user.Email,
                user.PhoneNumber,
                Points = account == null ? 0 : account.Points,
                LifetimePoints = account == null ? 0 : account.LifetimePoints,
                SavedPassengerCount = _db.SavedPassengers.Count(passenger => passenger.UserId == userId)
            }).SingleOrDefaultAsync(cancellationToken);
        if (summary == null)
            throw new TravelException(404, "AccountNotFound", "Account not found.");

        var nextTierTarget = LoyaltyTierRules.GetNextTierTarget(summary.LifetimePoints);

        return new AccountSummaryDto(
            summary.FullName,
            summary.Email ?? string.Empty,
            summary.PhoneNumber ?? string.Empty,
            summary.Points,
            summary.LifetimePoints,
            LoyaltyTierRules.GetTier(summary.LifetimePoints).ToString(),
            nextTierTarget,
            nextTierTarget - summary.LifetimePoints,
            summary.SavedPassengerCount);
    }

    public async Task<AccountProfileDto> UpdateProfileAsync(
        Guid userId,
        UpdateAccountProfileRequest request,
        CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            throw new TravelException(404, "AccountNotFound", "Account not found.");

        var fullName = request.FullName.Trim();
        var email = request.Email.Trim();
        var phoneNumber = request.PhoneNumber.Trim();
        var existingEmail = await _userRepository.GetByEmailAsync(email);
        if (existingEmail != null && existingEmail.Id != userId)
            throw new TravelException(409, "EmailAlreadyInUse", "This email address is already in use.");

        var existingPhone = await _userRepository.GetByPhoneNumberAsync(phoneNumber);
        if (existingPhone != null && existingPhone.Id != userId)
            throw new TravelException(409, "PhoneAlreadyInUse", "This phone number is already in use.");

        var emailChanged = !string.Equals(user.Email, email, StringComparison.OrdinalIgnoreCase);
        user.FullName = fullName;
        user.Email = email;
        user.PhoneNumber = phoneNumber;
        if (emailChanged)
            user.EmailConfirmed = false;

        var updatedUser = await _userRepository.UpdateAsync(user);
        if (updatedUser == null)
            throw new TravelException(400, "ProfileUpdateFailed", "The profile could not be updated.");

        if (emailChanged)
            await _authService.SendSignupOtpAsync(updatedUser);

        return new AccountProfileDto(
            updatedUser.FullName,
            updatedUser.Email ?? string.Empty,
            updatedUser.PhoneNumber ?? string.Empty,
            emailChanged);
    }

    public async Task<ReferralCodeDto> GetReferralCodeAsync(
        Guid userId,
        CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            throw new TravelException(404, "AccountNotFound", "Account not found.");
        if (!string.IsNullOrWhiteSpace(user.ReferralCode))
            return new ReferralCodeDto(user.ReferralCode);

        for (var attempt = 0; attempt < 5; attempt++)
        {
            var code = CreateReferralCode();
            if (await _userRepository.GetByReferralCodeAsync(code) != null)
                continue;

            user.ReferralCode = code;
            var updatedUser = await _userRepository.UpdateAsync(user);
            if (updatedUser != null)
                return new ReferralCodeDto(updatedUser.ReferralCode!);

            throw new TravelException(
                409,
                "ReferralCodeUnavailable",
                "The referral code could not be saved. Please try again.");
        }

        throw new TravelException(409, "ReferralCodeUnavailable", "A referral code could not be created. Please try again.");
    }

    private static string CreateReferralCode()
    {
        return string.Create(12, ReferralAlphabet, static (characters, alphabet) =>
        {
            for (var index = 0; index < characters.Length; index++)
                characters[index] = alphabet[RandomNumberGenerator.GetInt32(alphabet.Length)];
        });
    }

    public async Task DeleteSavedPassengerAsync(
        Guid userId,
        Guid passengerId,
        CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();

        // Filtering by UserId means a passenger belonging to another user returns 404, not 403,
        // so the endpoint doesn't reveal whether that ID exists.
        var passenger = await _db.SavedPassengers.SingleOrDefaultAsync(
            item => item.Id == passengerId && item.UserId == userId,
            cancellationToken);

        if (passenger == null)
            throw new TravelException(404, "SavedPassengerNotFound", "Saved passenger not found.");

        _db.SavedPassengers.Remove(passenger);
        await _db.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAccountAsync(
        Guid userId,
        DeleteAccountRequest request,
        CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();

        var user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            throw new TravelException(404, "AccountNotFound", "Account not found.");

        if (!user.IsActive)
            throw new TravelException(404, "AccountNotFound", "Account not found.");

        if (!await _userRepository.CheckPasswordAsync(user, request.Password))
            throw new TravelException(400, "InvalidPassword", "The password is incorrect.");

        user.IsActive = false;

        var updatedUser = await _userRepository.UpdateAsync(user);
        if (updatedUser == null)
            throw new TravelException(400, "AccountDeletionFailed", "The account could not be deleted.");

        // Revoke all refresh tokens so the account cannot be renewed.
        await _authService.LogoutAsync(userId);
    }
}
