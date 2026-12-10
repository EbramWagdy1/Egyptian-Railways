using AutoMapper;
using EgyptRailways.Application.DTOs;
using EgyptRailways.Infrastructure.Settings;
using EgyptRailways.Shared.Helpers;
using Microsoft.Extensions.Options;
using System.Net;
using System.Net.Mail;

namespace EgyptRailways.Application.Services
{
    public class EmailService
    {
        private readonly EmailSettings _settings;
        private readonly IMapper _mapper;

        public EmailService(IOptions<EmailSettings> settings, IMapper mapper)
        {
            _settings = settings.Value;
            _mapper = mapper;
        }

        public static string CreateEmailBody(string topic, string message, string link)
        {
            string template = $@"";
            return template;
        }

        public static string CreateOtpEmailBody(string heading, string message, string otp)
        {
            return $@"<!doctype html>
                <html>
                <body style='font-family:Arial,sans-serif;color:#202124'>
                    <h2>{heading}</h2>
                    <p>{message}</p>
                    <div style='font-size:32px;font-weight:bold;letter-spacing:8px;padding:16px 0'>{otp}</div>
                    <p>Do not share this code with anyone.</p>
                </body>
                </html>";
        }

        public async Task SendEmailAsync(EmailRequestDTO request)
        {
            try
            {
                using var message = _mapper.Map<MailMessage>(request);
                message.From = new MailAddress(_settings.FromEmail, _settings.FromName);
                message.To.Add(request.ToEmail);

                using var smtp = new SmtpClient(_settings.Host, _settings.Port)
                {
                    EnableSsl = _settings.EnableSSL,
                    Credentials = new NetworkCredential(
                        _settings.UserName,
                        _settings.Password)
                };

                await smtp.SendMailAsync(message);
            }
            catch (Exception ex)
            {
                await ExceptionLogger.Log(ex);
            }
        }
    }
}
