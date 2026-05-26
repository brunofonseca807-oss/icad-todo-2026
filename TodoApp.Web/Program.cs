using TodoApp.Web.Components;
using TodoApp.Web.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();

// AuthService com escopo por circuito (um por usuário conectado)
builder.Services.AddScoped<AuthService>();

// HttpClient nomeado para o login (sem necessidade de token)
builder.Services.AddHttpClient("ApiClient", client =>
{
    client.BaseAddress = new Uri("https://localhost:7000/");
});

// HttpClient tipado para TaskService (token injetado por ApplyAuth() em cada chamada)
builder.Services.AddHttpClient<TaskService>(client =>
{
    client.BaseAddress = new Uri("https://localhost:7000/");
});

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseAntiforgery();

app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();
