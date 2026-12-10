using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.StaffDTOs;

/// <summary>Administrator request to create a passenger account.</summary>
public sealed record CreatePassengerRequest
{
    [Required, EmailAddress, StringLength(256)]
    public required string Email { get; init; }

    [Required, StringLength(256)]
    public required string UserName { get; init; }

    [Required, StringLength(200)]
    public required string FullName { get; init; }

    [Required, StringLength(30)]
    public required string PhoneNumber { get; init; }

    [Required, MinLength(6)]
    public required string Password { get; init; }

    public bool IsForeigner { get; init; }

    [StringLength(14, MinimumLength = 14)]
    [RegularExpression(@"^\d{14}$")]
    public string? NationalIdNumber { get; init; }

    [StringLength(100)]
    public string? PassportNumber { get; init; }

    [StringLength(100)]
    public string? Nationality { get; init; }
}

/// <summary>Administrator request to update a passenger's profile and active state.</summary>
public sealed record UpdatePassengerRequest
{
    [Required, EmailAddress, StringLength(256)]
    public required string Email { get; init; }

    [Required, StringLength(256)]
    public required string UserName { get; init; }

    [Required, StringLength(200)]
    public required string FullName { get; init; }

    [Required, StringLength(30)]
    public required string PhoneNumber { get; init; }

    public required bool IsForeigner { get; init; }

    [StringLength(14, MinimumLength = 14)]
    [RegularExpression(@"^\d{14}$")]
    public string? NationalIdNumber { get; init; }

    [StringLength(100)]
    public string? PassportNumber { get; init; }

    [StringLength(100)]
    public string? Nationality { get; init; }

    public required bool IsActive { get; init; }
}

/// <summary>Passenger account details returned to administrators.</summary>
public sealed record AdminPassengerDto(
    Guid UserId,
    string FullName,
    string Email,
    string UserName,
    string PhoneNumber,
    bool IsForeigner,
    string? NationalIdNumber,
    string? PassportNumber,
    string? Nationality,
    bool IsActive);

/// <summary>Administrator request to update a cashier or conductor profile and assignment.</summary>
public sealed record UpdateStaffRequest
{
    [Required, EmailAddress, StringLength(256)]
    public required string Email { get; init; }

    [Required, StringLength(256)]
    public required string UserName { get; init; }

    [Required, StringLength(200)]
    public required string FullName { get; init; }

    [Required, StringLength(30)]
    public required string PhoneNumber { get; init; }

    [Required, StringLength(30)]
    public required string EmployeeCode { get; init; }

    [Required]
    public required Guid HomeStationId { get; init; }

    public Guid? TicketWindowId { get; init; }

    public required bool IsActive { get; init; }
}
