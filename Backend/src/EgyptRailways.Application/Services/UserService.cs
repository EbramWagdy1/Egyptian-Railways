using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Domain.Repositories;

namespace EgyptRailways.Application.Services
{
    public class UserService
    {
        private readonly IMapper _mapper;
        private readonly IUserRepository _userRepository;

        public UserService(IUserRepository userRepository, IMapper mapper)
        {
            _userRepository = userRepository;
            _mapper = mapper;
        }

        public async Task<IReadOnlyList<User>> GetAllByRoleAsync(
            string role,
            CancellationToken cancellationToken = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            return await _userRepository.GetAllInRoleAsync(role);
        }

        public Task<User?> GetByUserNameAsync(string userName)
        {
            return _userRepository.GetByUserNameAsync(userName);
        }

        public Task<User?> GetByEmailAsync(string email)
        {
            return _userRepository.GetByEmailAsync(email);
        }

        public Task<User?> GetByIdAsync(Guid id)
        {
            return _userRepository.GetByIdAsync(id);
        }

        public Task<User?> GetByPhoneNumberAsync(string phoneNumber)
        {
            return _userRepository.GetByPhoneNumberAsync(phoneNumber);
        }

        public Task<IReadOnlyList<string>> GetRolesAsync(User user)
        {
            return _userRepository.GetRolesAsync(user);
        }

        public async Task<User?> CreateAsync(CreatedUserDTO createdUserDTO)
        {
            var user = _mapper.Map<User>(createdUserDTO);
            var createdUser = await _userRepository.CreateAsync(user, createdUserDTO.Password);
            if (createdUser == null)
            {
                return null;
            }

            if (await _userRepository.AddToRoleAsync(createdUser, UserRole.Passenger.ToString()))
            {
                return createdUser;
            }

            await _userRepository.DeleteAsync(createdUser.Id);
            return null;
        }

        public async Task<User?> CreatePassengerAsync(
            CreatePassengerRequest request,
            CancellationToken cancellationToken = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var email = request.Email.Trim();
            var userName = request.UserName.Trim();
            var phoneNumber = request.PhoneNumber.Trim();
            if (await _userRepository.GetByEmailAsync(email) != null)
                throw new TravelException(409, "EmailAlreadyInUse", "This email address is already in use.");
            if (await _userRepository.GetByUserNameAsync(userName) != null)
                throw new TravelException(409, "UserNameAlreadyInUse", "This username is already in use.");
            if (await _userRepository.GetByPhoneNumberAsync(phoneNumber) != null)
                throw new TravelException(409, "PhoneAlreadyInUse", "This phone number is already in use.");

            var normalizedRequest = request with
            {
                Email = email,
                UserName = userName,
                PhoneNumber = phoneNumber,
                FullName = request.FullName.Trim(),
                PassportNumber = request.PassportNumber?.Trim(),
                Nationality = request.Nationality?.Trim()
            };
            return await CreateAsync(_mapper.Map<CreatedUserDTO>(normalizedRequest));
        }

        public async Task<User?> UpdatePassengerAsync(
            Guid userId,
            UpdatePassengerRequest request,
            CancellationToken cancellationToken = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var user = await _userRepository.GetByIdAsync(userId);
            if (user == null)
                return null;

            var roles = await _userRepository.GetRolesAsync(user);
            if (!roles.Contains(UserRole.Passenger.ToString(), StringComparer.Ordinal))
                return null;

            var email = request.Email.Trim();
            var userName = request.UserName.Trim();
            var phoneNumber = request.PhoneNumber.Trim();
            var existingEmail = await _userRepository.GetByEmailAsync(email);
            if (existingEmail != null && existingEmail.Id != userId)
                throw new TravelException(409, "EmailAlreadyInUse", "This email address is already in use.");

            var existingUserName = await _userRepository.GetByUserNameAsync(userName);
            if (existingUserName != null && existingUserName.Id != userId)
                throw new TravelException(409, "UserNameAlreadyInUse", "This username is already in use.");

            var existingPhone = await _userRepository.GetByPhoneNumberAsync(phoneNumber);
            if (existingPhone != null && existingPhone.Id != userId)
                throw new TravelException(409, "PhoneAlreadyInUse", "This phone number is already in use.");

            var emailChanged = !string.Equals(user.Email, email, StringComparison.OrdinalIgnoreCase);
            var normalizedRequest = request with
            {
                Email = email,
                UserName = userName,
                PhoneNumber = phoneNumber,
                FullName = request.FullName.Trim(),
                PassportNumber = request.PassportNumber?.Trim(),
                Nationality = request.Nationality?.Trim()
            };
            _mapper.Map(normalizedRequest, user);
            if (emailChanged)
                user.EmailConfirmed = false;

            return await _userRepository.UpdateAsync(user)
                ?? throw new TravelException(400, "PassengerUpdateFailed", "The passenger account could not be updated.");
        }

        public async Task<bool> DeactivatePassengerAsync(
            Guid userId,
            CancellationToken cancellationToken = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var user = await _userRepository.GetByIdAsync(userId);
            if (user == null)
                return false;

            var roles = await _userRepository.GetRolesAsync(user);
            if (!roles.Contains(UserRole.Passenger.ToString(), StringComparer.Ordinal))
                return false;

            user.IsActive = false;
            if (await _userRepository.UpdateAsync(user) == null)
                throw new TravelException(400, "PassengerDeactivationFailed", "The passenger account could not be deactivated.");

            return true;
        }
    }
}
