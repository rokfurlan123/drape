using System.Globalization;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.Extensions.FileProviders;

var builder = WebApplication.CreateBuilder(args);

var app = builder.Build();

var uploadRoot = Path.Combine(app.Environment.ContentRootPath, "uploads");
Directory.CreateDirectory(uploadRoot);
var usersDir = Path.Combine(uploadRoot, "users");
Directory.CreateDirectory(usersDir);
var assetsDir = Path.Combine(app.Environment.ContentRootPath, "assets");
Directory.CreateDirectory(assetsDir);
var turntablesDir = Path.Combine(app.Environment.ContentRootPath, "turntables");
Directory.CreateDirectory(turntablesDir);
var modelsDir = Path.Combine(app.Environment.ContentRootPath, "models");
Directory.CreateDirectory(modelsDir);

var contentTypes = new FileExtensionContentTypeProvider();
contentTypes.Mappings[".gltf"] = "model/gltf+json";
contentTypes.Mappings[".glb"] = "model/gltf-binary";

app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(uploadRoot),
    RequestPath = "/uploads"
});
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(turntablesDir),
    RequestPath = "/turntables"
});
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(modelsDir),
    RequestPath = "/models",
    ContentTypeProvider = contentTypes,
    OnPrepareResponse = ctx =>
    {
        ctx.Context.Response.Headers["Access-Control-Allow-Origin"] = "*";
    }
});

app.MapGet("/", () => "Drape backend online");

app.MapPost("/api/uploads", async (HttpRequest request) =>
{
    if (!request.HasFormContentType)
    {
        return Results.BadRequest(new { error = "Expected multipart form data." });
    }

    var form = await request.ReadFormAsync();
    var file = form.Files.FirstOrDefault();
    if (file is null || file.Length == 0)
    {
        return Results.BadRequest(new { error = "No file uploaded." });
    }

    var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
    var allowed = new HashSet<string> { ".jpg", ".jpeg", ".png" };
    if (!allowed.Contains(extension))
    {
        return Results.BadRequest(new { error = "Only .jpg and .png images are allowed." });
    }

    var id = Guid.NewGuid().ToString("N");
    var storedName = $"{id}{extension}";
    var storedPath = Path.Combine(uploadRoot, storedName);

    await using (var stream = File.Create(storedPath))
    {
        await file.CopyToAsync(stream);
    }

    return Results.Ok(new
    {
        id,
        originalName = file.FileName,
        fileName = storedName,
        size = file.Length,
        url = $"/uploads/{storedName}"
    });
});

app.MapGet("/api/uploads/users", () =>
{
    var files = Directory.GetFiles(usersDir)
        .Select(Path.GetFileName)
        .Where(name => !string.IsNullOrWhiteSpace(name))
        .ToArray();

    return Results.Ok(files);
});

app.MapGet("/api/uploads/users/{fileName}", (string fileName) =>
{
    var safeName = Path.GetFileName(fileName);
    var filePath = Path.Combine(usersDir, safeName);
    if (!System.IO.File.Exists(filePath))
    {
        return Results.NotFound();
    }

    var provider = new FileExtensionContentTypeProvider();
    if (!provider.TryGetContentType(filePath, out var contentType))
    {
        contentType = "application/octet-stream";
    }

    return Results.File(filePath, contentType);
});

app.MapPost("/api/body-model", async (HttpRequest request) =>
{
    var input = await request.ReadFromJsonAsync<BodyModelRequest>();
    if (input is null)
    {
        return Results.BadRequest(new { error = "Invalid JSON body." });
    }

    var templatePath = Path.Combine(assetsDir, "lowpoly_body.gltf");
    if (!System.IO.File.Exists(templatePath))
    {
        return Results.NotFound(new { error = "Template model not found." });
    }

    // Very simple scaling: height -> Y, weight -> X/Z
    var heightCm = input.HeightCm <= 0 ? 170.0 : input.HeightCm;
    var weightKg = input.WeightKg <= 0 ? 70.0 : input.WeightKg;
    var scaleY = heightCm / 170.0;
    var scaleXZ = Math.Clamp(weightKg / 70.0, 0.7, 1.5);

    var gltf = await System.IO.File.ReadAllTextAsync(templatePath);
    gltf = gltf
        .Replace("SCALE_X", scaleXZ.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture))
        .Replace("SCALE_Y", scaleY.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture))
        .Replace("SCALE_Z", scaleXZ.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture));

    return Results.Text(gltf, "model/gltf+json");
});

app.MapGet("/api/body-model", (double? heightCm, double? weightKg) =>
{
    var templatePath = Path.Combine(assetsDir, "lowpoly_body.gltf");
    if (!System.IO.File.Exists(templatePath))
    {
        return Results.NotFound(new { error = "Template model not found." });
    }

    var h = heightCm is null or <= 0 ? 170.0 : heightCm.Value;
    var w = weightKg is null or <= 0 ? 70.0 : weightKg.Value;
    var scaleY = h / 170.0;
    var scaleXZ = Math.Clamp(w / 70.0, 0.7, 1.5);

    var gltf = System.IO.File.ReadAllText(templatePath);
    gltf = gltf
        .Replace("SCALE_X", scaleXZ.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture))
        .Replace("SCALE_Y", scaleY.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture))
        .Replace("SCALE_Z", scaleXZ.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture));

    return Results.Text(gltf, "model/gltf+json");
});

app.MapPost("/api/body-request", (BodyRequest request) =>
{
    if (request.HeightCm <= 0 ||
        request.ChestCm <= 0 ||
        request.WaistCm <= 0 ||
        request.ShoulderCm <= 0 ||
        request.SleeveCm <= 0 ||
        request.InseamCm <= 0)
    {
        return Results.BadRequest(new { error = "All measurements must be provided." });
    }

    if (request.ImageIds is null || request.ImageIds.Length == 0)
    {
        return Results.BadRequest(new { error = "At least one imageId is required." });
    }

    // For now, just echo back the request and a fake job id.
    return Results.Ok(new
    {
        jobId = Guid.NewGuid().ToString("N"),
        received = request
    });
});

app.MapPost("/api/body-models", (BodyModelBuildRequest request) =>
{
    if (request.HeightCm <= 0 ||
        request.ChestCm <= 0 ||
        request.WaistCm <= 0 ||
        request.ShoulderCm <= 0 ||
        request.SleeveCm <= 0 ||
        request.InseamCm <= 0)
    {
        return Results.BadRequest(new { error = "All measurements must be provided." });
    }

    if (string.IsNullOrWhiteSpace(request.ImageId))
    {
        return Results.BadRequest(new { error = "ImageId is required." });
    }

    var modelId = Guid.NewGuid().ToString("N");
    var modelPath = Path.Combine(modelsDir, $"{modelId}.gltf");
    var gltf = BodyModeling.BuildParametricGltf(request, 0.82, 0.75, 0.70);
    File.WriteAllText(modelPath, gltf);

    return Results.Ok(new
    {
        id = modelId,
        url = $"/models/{modelId}.gltf"
    });
});

app.MapPost("/api/turntable", (TurntableRequest request) =>
{
    if (request.HeightCm <= 0 ||
        request.ChestCm <= 0 ||
        request.WaistCm <= 0 ||
        request.ShoulderCm <= 0 ||
        request.SleeveCm <= 0 ||
        request.InseamCm <= 0)
    {
        return Results.BadRequest(new { error = "All measurements must be provided." });
    }

    if (request.ImageIds is null || request.ImageIds.Length == 0)
    {
        return Results.BadRequest(new { error = "At least one imageId is required." });
    }

    var jobId = Guid.NewGuid().ToString("N");
    var urls = Array.Empty<string>();

    return Results.Ok(new
    {
        jobId,
        frames = urls,
        skinColor = "#D1BEAE"
    });
});

app.Run();
