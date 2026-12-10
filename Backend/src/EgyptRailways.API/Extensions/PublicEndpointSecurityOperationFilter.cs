using Microsoft.AspNetCore.Authorization;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace EgyptRailways.API.Extensions;

public sealed class PublicEndpointSecurityOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        var methodAttributes = context.MethodInfo.GetCustomAttributes(inherit: true);
        var controllerAttributes = context.MethodInfo.DeclaringType?.GetCustomAttributes(inherit: true)
            ?? Array.Empty<object>();
        var attributes = methodAttributes.Concat(controllerAttributes);
        var allowsAnonymous = attributes.OfType<IAllowAnonymous>().Any();
        var requiresAuthorization = attributes.OfType<IAuthorizeData>().Any();

        if (allowsAnonymous || !requiresAuthorization)
            operation.Security = new List<OpenApiSecurityRequirement>();
    }
}