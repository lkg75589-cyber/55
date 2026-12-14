// C#: ASP.NET Core API gateway
using System.Net.Http.Json;
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddHttpClient();
var app = builder.Build();
app.MapGet("/health", () => Results.Ok(new { service="gateway-csharp", status="ok" }));
app.MapPost("/api/students", async (Student input, IHttpClientFactory clients) => {
    if (string.IsNullOrWhiteSpace(input.Name)) return Results.BadRequest(new { error="Name required" });
    var client = clients.CreateClient();
    var analyticsUrl = Environment.GetEnvironmentVariable("PYTHON_ANALYTICS_URL");
    object analysis = new { note="Analytics service not configured" };
    if (!string.IsNullOrWhiteSpace(analyticsUrl)) {
        try { analysis = await client.GetFromJsonAsync<object>($"{analyticsUrl}/health") ?? analysis; }
        catch { analysis = new { note="Analytics service unavailable" }; }
    }
    return Results.Ok(new { student=input.Name, saved=false, gateway="C#", analytics=analysis });
});
app.Run();
record Student(string Name);
