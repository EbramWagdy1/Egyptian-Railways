using Microsoft.OpenApi;
using System.Reflection;

namespace EgyptRailways.API.Extensions
{
    public static class SwaggerExtensions
    {
        public static IServiceCollection AddSwaggerWithJwt(
            this IServiceCollection services)
        {
            services.AddSwaggerGen(options =>
            {
                options.SwaggerDoc("v1", new OpenApiInfo
                {
                    Title = "Egypt Railways API",
                    Version = "v1",
                    Description = """
                        Backend API for the Egyptian Railways app. It serves three clients:
                        passengers (sign up, search trips, book seats, manage tickets, live tracking,
                        rewards, support), cashiers (activate tickets at station windows), and
                        conductors (check passengers on board).

                        Trains run on a fixed timetable. Tickets must be activated by QR code at the
                        station before the cutoff (30 minutes before departure), or they are
                        auto-cancelled and a fine of 1/8 of the ticket price applies.
                        """,

                    Contact = new OpenApiContact
                    {
                        Name = "Egypt Railways Support Team",
                        Email = "railwayegypt6@gmail.com"
                    },

                    License = new OpenApiLicense
                    {
                        Name = "MIT License",
                        Url = new Uri("https://opensource.org/license/mit")
                    }
                });

                options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
                {
                    Name = "Authorization",
                    Type = SecuritySchemeType.Http,
                    Scheme = "bearer",
                    BearerFormat = "JWT",
                    In = ParameterLocation.Header,
                    Description = "Enter only the access token from the login response. Do not include the 'Bearer' prefix."
                });

                options.AddSecurityRequirement(document =>
                    new OpenApiSecurityRequirement
                    {
                        [new OpenApiSecuritySchemeReference("Bearer", document)] = []
                    });
                options.OperationFilter<PublicEndpointSecurityOperationFilter>();

                var xmlFile = $"{Assembly.GetExecutingAssembly().GetName().Name}.xml";
                var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);

                if (File.Exists(xmlPath))
                    options.IncludeXmlComments(xmlPath);
            });

            return services;
        }
    }
}
