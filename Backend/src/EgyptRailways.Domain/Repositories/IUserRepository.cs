using EgyptRailways.Domain.Entities.Users;

namespace EgyptRailways.Domain.Repositories
{
    public interface IUserRepository
    {
        Task<IReadOnlyList<User>> GetAllAsync(CancellationToken cancellationToken = default);
        Task<IReadOnlyList<User>> GetAllInRoleAsync(string role);
        Task<User?> GetByUserNameAsync(string userName);
        Task<User?> GetByEmailAsync(string email);
        Task<User?> GetByReferralCodeAsync(string referralCode);
        Task<User?> GetByIdAsync(Guid id);
        Task<User?> GetByPhoneNumberAsync(string phoneNumber);
        Task<IReadOnlyList<string>> GetRolesAsync(User user);
        Task<User?> CreateAsync(User user, string password);
        Task<bool> AddToRoleAsync(User user, string role);
        Task<bool> CheckPasswordAsync(User user, string password);
        Task<bool> CheckPasswordForSignInAsync(User user, string password);
        Task<string> GenerateEmailConfirmationTokenAsync(User user);
        Task<bool> ConfirmEmailAsync(User user, string token);
        Task<string> GeneratePasswordResetTokenAsync(User user);
        Task<bool> ResetPasswordAsync(User user, string token, string newPassword);
        Task<User?> UpdateAsync(User user);
        Task<bool> DeleteAsync(Guid id);
    }
}
