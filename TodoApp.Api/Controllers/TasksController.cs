using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TodoApp.Api.Data;
using TodoApp.Api.DTOs;
using TodoApp.Api.Models;

namespace TodoApp.Api.Controllers;

[ApiController]
[Route("api/tasks")]
[Authorize]
public class TasksController(AppDbContext db) : ControllerBase
{
    // "sub" claim com MapInboundClaims = false mantém o nome original do JWT
    private int CurrentUserId =>
        int.Parse(User.FindFirstValue(JwtRegisteredClaimNames.Sub)!);

    private static string DifficultyLabel(byte d) => d switch
    {
        1 => "Fácil",
        2 => "Médio",
        3 => "Difícil",
        _ => "?"
    };

    private static TaskResponse ToResponse(TaskItem t) => new()
    {
        Id             = t.Id,
        Title          = t.Title,
        Description    = t.Description,
        DueDate        = t.DueDate,
        Difficulty     = t.Difficulty,
        DifficultyLabel = DifficultyLabel(t.Difficulty),
        IsCompleted    = t.IsCompleted,
        UserId         = t.UserId,
        Username       = t.User?.Username ?? string.Empty
    };

    // GET /api/tasks/{id}
    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id)
    {
        var task = await db.Tasks
            .AsNoTracking()
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id);

        if (task is null) return NotFound();
        if (task.UserId != CurrentUserId) return Forbid();

        return Ok(ToResponse(task));
    }

    // GET /api/tasks
    // GET /api/tasks?search=termo
    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? search)
    {
        var query = db.Tasks
            .AsNoTracking()
            .Include(t => t.User)
            .Where(t => t.UserId == CurrentUserId);

        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(t =>
                t.Title.Contains(search) ||
                (t.Description != null && t.Description.Contains(search)));

        // ToListAsync materializa antes do Select para evitar tradução EF inválida
        var items = await query
            .OrderBy(t => t.IsCompleted)
            .ThenBy(t => t.DueDate)
            .ToListAsync();

        return Ok(items.Select(ToResponse));
    }

    // POST /api/tasks
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] TaskRequest request)
    {
        var task = new TaskItem
        {
            Title       = request.Title,
            Description = request.Description,
            DueDate     = request.DueDate,
            Difficulty  = request.Difficulty,
            IsCompleted = false,
            UserId      = CurrentUserId
        };

        db.Tasks.Add(task);
        await db.SaveChangesAsync();

        // Carrega a navegação User para poder montar a resposta completa
        await db.Entry(task).Reference(t => t.User).LoadAsync();

        return CreatedAtAction(nameof(GetAll), ToResponse(task));
    }

    // PUT /api/tasks/{id}
    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, [FromBody] TaskRequest request)
    {
        var task = await db.Tasks
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id);

        if (task is null)    return NotFound();
        if (task.UserId != CurrentUserId) return Forbid();

        task.Title       = request.Title;
        task.Description = request.Description;
        task.DueDate     = request.DueDate;
        task.Difficulty  = request.Difficulty;
        task.IsCompleted = request.IsCompleted;

        await db.SaveChangesAsync();
        return Ok(ToResponse(task));
    }

    // DELETE /api/tasks/{id}
    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var task = await db.Tasks.FirstOrDefaultAsync(t => t.Id == id);

        if (task is null)    return NotFound();
        if (task.UserId != CurrentUserId) return Forbid();

        db.Tasks.Remove(task);
        await db.SaveChangesAsync();
        return NoContent();
    }
}
