using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Application.DTOs.AuthDTOs;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Users;
using System.Net.Mail;

namespace EgyptRailways.Application.Mappings
{
    public class DomainProfile : Profile
    {
        public DomainProfile()
        {
            CreateMap<User, UserDTO>()
                .ForMember(destination => destination.IsForeigner,
                    options => options.MapFrom(source => source.PassengerType == PassengerType.Foreigner))
                .ForMember(destination => destination.NationalIdNumber,
                    options => options.MapFrom(source => source.NationalId))
                .ForMember(destination => destination.NationalityEnglish,
                    options => options.MapFrom(source => source.Nationality));

            CreateMap<UserDTO, User>()
                .ForMember(destination => destination.PassengerType,
                    options => options.MapFrom(source => source.IsForeigner ? PassengerType.Foreigner : PassengerType.Egyptian))
                .ForMember(destination => destination.NationalId,
                    options => options.MapFrom(source => source.NationalIdNumber))
                .ForMember(destination => destination.Nationality,
                    options => options.MapFrom(source => source.NationalityEnglish))
                .ForMember(destination => destination.PasswordHash, options => options.Ignore())
                .ForMember(destination => destination.SecurityStamp, options => options.Ignore())
                .ForMember(destination => destination.ConcurrencyStamp, options => options.Ignore());

            CreateMap<CreatedUserDTO, User>()
                .IncludeBase<UserDTO, User>();

            CreateMap<CreatePassengerRequest, CreatedUserDTO>()
                .ForMember(destination => destination.NationalityEnglish,
                    options => options.MapFrom(source => source.Nationality))
                .ForMember(destination => destination.NationalityArabic,
                    options => options.MapFrom(source => (string?)null));

            CreateMap<UpdatePassengerRequest, User>()
                .ForMember(destination => destination.PassengerType,
                    options => options.MapFrom(source => source.IsForeigner ? PassengerType.Foreigner : PassengerType.Egyptian))
                .ForMember(destination => destination.NationalId,
                    options => options.MapFrom(source => source.NationalIdNumber));

            CreateMap<User, AdminPassengerDto>()
                .ForCtorParam(nameof(AdminPassengerDto.UserId),
                    options => options.MapFrom(source => source.Id))
                .ForCtorParam(nameof(AdminPassengerDto.IsForeigner),
                    options => options.MapFrom(source => source.PassengerType == PassengerType.Foreigner))
                .ForCtorParam(nameof(AdminPassengerDto.NationalIdNumber),
                    options => options.MapFrom(source => source.NationalId))
                .ForCtorParam(nameof(AdminPassengerDto.Email),
                    options => options.MapFrom(source => source.Email ?? string.Empty))
                .ForCtorParam(nameof(AdminPassengerDto.UserName),
                    options => options.MapFrom(source => source.UserName ?? string.Empty))
                .ForCtorParam(nameof(AdminPassengerDto.PhoneNumber),
                    options => options.MapFrom(source => source.PhoneNumber ?? string.Empty));

            CreateMap<Staff, StaffProfileDto>()
                .ForCtorParam(nameof(StaffProfileDto.FullName),
                    options => options.MapFrom(source => source.User.FullName))
                .ForCtorParam(nameof(StaffProfileDto.Email),
                    options => options.MapFrom(source => source.User.Email))
                .ForCtorParam(nameof(StaffProfileDto.Role),
                    options => options.MapFrom(source => source.Role.ToString()))
                .ForCtorParam(nameof(StaffProfileDto.HomeStation),
                    options => options.MapFrom(source => source.HomeStation.NameEn))
                .ForCtorParam(nameof(StaffProfileDto.WindowNumber),
                    options => options.MapFrom(source => source.TicketWindow == null ? (int?)null : source.TicketWindow.Number));

            CreateMap<Notification, NotificationDto>()
                .ForCtorParam(nameof(NotificationDto.Type),
                    options => options.MapFrom(source => source.Type.ToString()))
                .ForCtorParam(nameof(NotificationDto.Title),
                    options => options.MapFrom(source => source.TitleEn))
                .ForCtorParam(nameof(NotificationDto.Body),
                    options => options.MapFrom(source => source.BodyEn))
                .ForCtorParam(nameof(NotificationDto.TripRunId),
                    options => options.MapFrom(source => source.TrainRunId))
                .ForCtorParam(nameof(NotificationDto.CreatedAt),
                    options => options.MapFrom(source => source.CreatedAtUtc));

            CreateMap<TokenPairData, TokenResponseDTO>();

            CreateMap<EmailRequestDTO, MailMessage>()
                .ForMember(destination => destination.Subject,
                    options => options.MapFrom(source => source.Subject))
                .ForMember(destination => destination.Body,
                    options => options.MapFrom(source => source.Body))
                .ForMember(destination => destination.IsBodyHtml,
                    options => options.MapFrom(source => source.IsHtml))
                .ForMember(destination => destination.To, options => options.Ignore())
                .ForMember(destination => destination.From, options => options.Ignore());
        }
    }
}
