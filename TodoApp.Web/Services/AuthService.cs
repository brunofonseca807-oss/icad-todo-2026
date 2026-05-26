namespace TodoApp.Web.Services;

public class AuthService
{
    public string? Token    { get; private set; }
    public string? Username { get; private set; }
    public bool IsAuthenticated => !string.IsNullOrEmpty(Token);

    public event Action? StateChanged;

    public void Login(string token, string username)
    {
        Token    = token;
        Username = username;
        StateChanged?.Invoke();
    }

    public void Logout()
    {
        Token    = null;
        Username = null;
        StateChanged?.Invoke();
    }
}
