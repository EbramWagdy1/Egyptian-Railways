using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Infrastructure.Repositories
{
    public class UserRepository : IUserRepository
    {
        private readonly UserManager<User> _userManager;

        public UserRepository(UserManager<User> userManager)
        {
            _userManager = userManager;
        }

        public async Task<IReadOnlyList<User>> GetAllAsync(CancellationToken cancellationToken = default)
        {
            return await _userManager.Users.AsNoTracking().ToListAsync(cancellationToken);
        }

        public async Task<IReadOnlyList<User>> GetAllInRoleAsync(string role)
        {
            return (await _userManager.GetUsersInRoleAsync(role)).ToList();
        }

        public Task<User?> GetByUserNameAsync(string userName)
        {
            return _userManager.FindByNameAsync(userName);
        }

        public Task<User?> GetByEmailAsync(string email)
        {
            return _userManager.FindByEmailAsync(email);
        }

        public Task<User?> GetByReferralCodeAsync(string referralCode)
        {
            return _userManager.Users.SingleOrDefaultAsync(
                user => user.ReferralCode == referralCode);
        }

        public Task<User?> GetByIdAsync(Guid id)
        {
            return _userManager.FindByIdAsync(id.ToString());
        }

        public async Task<User?> GetByPhoneNumberAsync(string phoneNumber)
        {
            return await _userManager.Users.SingleOrDefaultAsync(
                user => user.PhoneNumber == phoneNumber);
        }

        public async Task<IReadOnlyList<string>> GetRolesAsync(User user)
        {
            var roles = await _userManager.GetRolesAsync(user);
            return roles.ToList();
        }

        public async Task<User?> CreateAsync(User user, string password)
        {
            var result = await _userManager.CreateAsync(user, password);
            return result.Succeeded ? user : null;
        }

        public async Task<bool> AddToRoleAsync(User user, string role)
        {
            var result = await _userManager.AddToRoleAsync(user, role);
            return result.Succeeded;
        }

        public Task<bool> CheckPasswordAsync(User user, string password)
        {
            return _userManager.CheckPasswordAsync(user, password);
        }

        public async Task<bool> CheckPasswordForSignInAsync(User user, string password)
        {
            if (await _userManager.IsLockedOutAsync(user))
                return false;

            var passwordMatches = await _userManager.CheckPasswordAsync(user, password);
            var result = passwordMatches
                ? await _userManager.ResetAccessFailedCountAsync(user)
                : await _userManager.AccessFailedAsync(user);
            if (!result.Succeeded)
                throw new InvalidOperationException("The staff sign-in lockout state could not be updated.");

            return passwordMatches;
        }

        public Task<string> GenerateEmailConfirmationTokenAsync(User user)
        {
            return _userManager.GenerateEmailConfirmationTokenAsync(user);
        }

        public async Task<bool> ConfirmEmailAsync(User user, string token)
        {
            var result = await _userManager.ConfirmEmailAsync(user, token);
            return result.Succeeded;
        }

        public Task<string> GeneratePasswordResetTokenAsync(User user)
        {
            return _userManager.GeneratePasswordResetTokenAsync(user);
        }

        public async Task<bool> ResetPasswordAsync(User user, string token, string newPassword)
        {
            var result = await _userManager.ResetPasswordAsync(user, token, newPassword);
            return result.Succeeded;
        }

        public async Task<User?> UpdateAsync(User user)
        {
            var result = await _userManager.UpdateAsync(user);
            return result.Succeeded ? user : null;
        }

        public async Task<bool> DeleteAsync(Guid id)
        {
            var user = await _userManager.FindByIdAsync(id.ToString());
            if (user == null)
            {
                return false;
            }

            var result = await _userManager.DeleteAsync(user);
            return result.Succeeded;
        }
    }
}
