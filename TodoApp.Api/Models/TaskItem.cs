namespace TodoApp.Api.Models;

public class TaskItem
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public DateOnly? DueDate { get; set; }

    // 1 = Fácil | 2 = Médio | 3 = Difícil
    public byte Difficulty { get; set; } = 1;

    public bool IsCompleted { get; set; }

    public int UserId { get; set; }
    public User User { get; set; } = null!;
}
