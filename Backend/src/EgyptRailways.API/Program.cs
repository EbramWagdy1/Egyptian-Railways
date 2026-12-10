using EgyptRailways.API.Extensions;
using EgyptRailways.API.Hubs;
using EgyptRailways.API.Middleware;

namespace EgyptRailways.API
{
    public class Program
    {
        public static void Main(string[] args)
        {
            var builder = WebApplication.CreateBuilder(args);

            builder.Services.AddControllers();
            builder.Services.AddSignalR();
            builder.Services.AddDataProtection();

            // Register your other services here
            builder.Services.AddSwaggerWithJwt();
            builder.Services.AddInfrastructureServices(builder.Configuration);
            builder.Services.AddJwtAuthenticationAsync(builder.Configuration);
            builder.Services.AddApplicationServices();
            builder.Services.AddEmailService(builder.Configuration);

            var app = builder.Build();

            app.UseMiddleware<GlobalExceptionHandlerMiddleware>();

            //if (app.Environment.IsDevelopment())
            //{
            app.UseSwagger();
            app.UseSwaggerUI(options =>
            {
                options.SwaggerEndpoint("/swagger/v1/swagger.json", "v1");
            });
            //}

            app.UseHttpsRedirection();

            app.UseAuthentication();
            app.UseAuthorization();

            app.MapControllers();
            app.MapHub<SeatsHub>("/hubs/seats");
            app.MapHub<NotificationsHub>("/hubs/notifications");
            app.MapHub<TrackingHub>("/hubs/tracking");

            app.Run();
        }
    }
}
