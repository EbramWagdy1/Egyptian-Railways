using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace EgyptRailways.Application.DTOs
{
    /// <summary>Represents user information returned or submitted by API operations.</summary>
    /// <remarks>Identity-specific fields are stored by ASP.NET Core Identity; passenger identification fields are specific to Egyptian or foreign travelers.</remarks>
    public class UserDTO
    {
        /// <summary>Gets or sets the unique identifier of the account.</summary>
        [JsonIgnore]
        public Guid Id { get; set; }
        /// <summary>Gets or sets the user's display name.</summary>
        [Required(ErrorMessage = "Full name is required.")]
        public string FullName { get; set; } = default!;
        /// <summary>Gets or sets the user's email address.</summary>
        [Required(ErrorMessage = "Email is required."), EmailAddress(ErrorMessage = "Invalid email address.")]
        public string Email { get; set; } = default!;
        /// <summary>Gets or sets the unique username.</summary>
        [Required(ErrorMessage = "Username is required.")]
        public string UserName { get; set; } = default!;
        /// <summary>Gets or sets the user's phone number.</summary>
        [Required(ErrorMessage = "Phone number is required.")]
        public string PhoneNumber { get; set; } = default!;

        /// <summary>Indicates whether the passenger is a foreigner.</summary>
        [DefaultValue(false)]
        public bool IsForeigner { get; set; } = false;
        /// <summary>Gets or sets the nationality name in Arabic.</summary>
        [DefaultValue("مصر")]
        public string? NationalityArabic { get; set; } = "مصر";
        /// <summary>Gets or sets the nationality name in English.</summary>
        [DefaultValue("Egypt")]
        public string? NationalityEnglish { get; set; } = "Egypt";
        /// <summary>Gets or sets the Egyptian national ID where applicable.</summary>
        [RegularExpression(@"^\d{14}$", ErrorMessage = "National ID must be a 14-digit number.")]
        [StringLength(14, MinimumLength = 14, ErrorMessage = "National ID must be exactly 14 digits.")]
        public string? NationalIdNumber { get; set; }
        /// <summary>Gets or sets the passport number for foreign passengers.</summary>
        public string? PassportNumber { get; set; }

    }

    /// <summary>Contains the fields required to create a new application user.</summary>
    public class CreatedUserDTO : UserDTO
    {
        /// <summary>Gets or sets the initial account password.</summary>
        [Required(ErrorMessage = "Password is required.")]
        [MinLength(6, ErrorMessage = "Password must be at least 6 characters long.")]
        public string Password { get; set; } = default!;

        /// <summary>Gets or sets the optional referral code shared by the inviting passenger.</summary>
        [StringLength(12, MinimumLength = 12)]
        public string? ReferralCode { get; set; }
    }
}
