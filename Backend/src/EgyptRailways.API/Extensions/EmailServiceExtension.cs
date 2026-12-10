using EgyptRailways.Application.Services;
using EgyptRailways.Infrastructure.Settings;

namespace EgyptRailways.API.Extensions
{
    public static class EmailServiceExtensions
    {
        public static IServiceCollection AddEmailService(
            this IServiceCollection services,
            IConfiguration configuration)
        {
            services.Configure<EmailSettings>(configuration.GetSection(EmailSettings.SectionName));
            services.AddScoped<EmailService>();

            return services;
        }
    }
}
