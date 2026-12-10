using EgyptRailways.Application.Services;
using EgyptRailways.Infrastructure.Settings;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Security.Claims;
using System.Text.Json;

namespace EgyptRailways.API.Extensions
{
    public static class JwtAuthenticationExtensions
    {
        public static IServiceCollection AddJwtAuthenticationAsync(this IServiceCollection services, IConfiguration configuration)
        {
            services.AddScoped<TokenService>();
            var jwtSection = configuration.GetSection(JwtSettings.SectionName);
            services.Configure<JwtSettings>(jwtSection);

            var settings = jwtSection.Get<JwtSettings>();

            if (settings == null || string.IsNullOrEmpty(settings.Key))
            {
                ExceptionLogger.Log(new Exception("JWT Signing Key is missing from configuration!"));
                throw new InvalidOperationException("JWT Signing Key is missing from configuration!");
            }

            var key = Convert.FromBase64String(settings.Key!);

            services.AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
            })
            .AddJwtBearer(options =>
            {
                options.MapInboundClaims = false;
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = settings.Issuer,
                    ValidateAudience = true,
                    ValidAudience = settings.Audience,
                    ValidateLifetime = true,
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(key),
                    NameClaimType = ClaimTypes.Name,
                    RoleClaimType = ClaimTypes.Role
                };
                // فزلكة مني بس لو احتاجتها
                options.Events = new JwtBearerEvents
                {
                    OnMessageReceived = context =>
                    {
                        var accessToken = context.Request.Query["access_token"];
                        var requestPath = context.HttpContext.Request.Path;
                        if (!string.IsNullOrEmpty(accessToken) &&
                            (requestPath.StartsWithSegments("/hubs/seats") ||
                             requestPath.StartsWithSegments("/hubs/notifications") ||
                             requestPath.StartsWithSegments("/hubs/tracking")))
                        {
                            context.Token = accessToken;
                        }

                        return Task.CompletedTask;
                    },
                    // 401 – not authenticated (no token / expired token)
                    OnChallenge = async context =>
                    {
                        context.HandleResponse(); // suppress default response

                        context.Response.StatusCode = 401;
                        context.Response.ContentType = "application/json";

                        var response = new ApiErrorResponse { Message = "You are not signed in. Please log in to continue." };

                        await context.Response.WriteAsync(JsonSerializer.Serialize(response));
                    },

                    // 403 – authenticated but wrong role
                    OnForbidden = async context =>
                    {
                        context.Response.StatusCode = 403;
                        context.Response.ContentType = "application/json";

                        var response = new ApiErrorResponse { Message = "You do not have permission to access this resource." };

                        await context.Response.WriteAsync(JsonSerializer.Serialize(response));
                    }
                };
            });

            return services;
        }
    }
}
