using Npgsql;
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddCors(options => options.AddDefaultPolicy(policy =>
    policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));
builder.Services.AddHttpClient();
var app = builder.Build();
app.UseCors();
var connectionString = Environment.GetEnvironmentVariable("DATABASE_URL")
    ?? "Host=localhost;Port=5432;Database=codeverse;Username=codeverse;Password=change-me";
app.MapGet("/health", () => Results.Ok(new { service = "CODEVERSE C# API", status = "ok" }));
app.MapPost("/api/students", async (StudentRequest input) =>
{
    if (string.IsNullOrWhiteSpace(input.Name) || input.Name.Trim().Length > 120)
        return Results.BadRequest(new { error = "Name must contain 1 to 120 characters." });
    await using var connection = new NpgsqlConnection(connectionString);
    await connection.OpenAsync();
    await using var command = new NpgsqlCommand(
        "INSERT INTO students(name) VALUES (@name) RETURNING id", connection);
    command.Parameters.AddWithValue("name", input.Name.Trim());
    var id = await command.ExecuteScalarAsync();
    return Results.Created($"/api/students/{id}", new {
        id, name = input.Name.Trim(), saved = true, handledBy = "C# + PostgreSQL"
    });
});
app.Run();
record StudentRequest(string Name);