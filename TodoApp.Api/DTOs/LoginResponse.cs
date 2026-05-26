namespace TodoApp.Api.DTOs;

public record LoginResponse(string Token, DateTime ExpiresAt, string Username);
