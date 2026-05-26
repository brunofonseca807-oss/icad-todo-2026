namespace TodoApp.Api.DTOs;

public class TaskResponse
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public DateOnly? DueDate { get; set; }
    public byte Difficulty { get; set; }
    public string DifficultyLabel { get; set; } = string.Empty;
    public bool IsCompleted { get; set; }
    public int UserId { get; set; }
    public string Username { get; set; } = string.Empty;
}
