using System.Net.Http.Headers;
using System.Net.Http.Json;
using TodoApp.Api.DTOs;

namespace TodoApp.Web.Services;

public class TaskService(HttpClient http, AuthService auth)
{
    // Injeta o Bearer token antes de cada chamada à API
    private void ApplyAuth() =>
        http.DefaultRequestHeaders.Authorization =
            auth.IsAuthenticated
                ? new AuthenticationHeaderValue("Bearer", auth.Token)
                : null;

    public async Task<List<TaskResponse>> GetTasksAsync(string? search = null)
    {
        ApplyAuth();
        var url = string.IsNullOrWhiteSpace(search)
            ? "api/tasks"
            : $"api/tasks?search={Uri.EscapeDataString(search)}";
        return await http.GetFromJsonAsync<List<TaskResponse>>(url) ?? [];
    }

    public async Task<TaskResponse?> GetTaskAsync(int id)
    {
        ApplyAuth();
        return await http.GetFromJsonAsync<TaskResponse>($"api/tasks/{id}");
    }

    public async Task<TaskResponse?> CreateTaskAsync(TaskRequest request)
    {
        ApplyAuth();
        var r = await http.PostAsJsonAsync("api/tasks", request);
        r.EnsureSuccessStatusCode();
        return await r.Content.ReadFromJsonAsync<TaskResponse>();
    }

    public async Task<TaskResponse?> UpdateTaskAsync(int id, TaskRequest request)
    {
        ApplyAuth();
        var r = await http.PutAsJsonAsync($"api/tasks/{id}", request);
        r.EnsureSuccessStatusCode();
        return await r.Content.ReadFromJsonAsync<TaskResponse>();
    }

    public async Task DeleteTaskAsync(int id)
    {
        ApplyAuth();
        var r = await http.DeleteAsync($"api/tasks/{id}");
        r.EnsureSuccessStatusCode();
    }
}
