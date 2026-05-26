using System.ComponentModel.DataAnnotations;

namespace TodoApp.Api.DTOs;

public class TaskRequest
{
    [Required, MaxLength(200)]
    public string Title { get; set; } = string.Empty;

    public string? Description { get; set; }

    public DateOnly? DueDate { get; set; }

    [Range(1, 3)]
    public byte Difficulty { get; set; } = 1;

    public bool IsCompleted { get; set; }
}
