using Microsoft.AspNetCore.Components;
using TodoApp.Web.Services;

namespace TodoApp.Web.Components;

public abstract class AuthorizedComponentBase : ComponentBase
{
    [Inject] protected AuthService AuthService { get; set; } = default!;
    [Inject] protected NavigationManager Nav    { get; set; } = default!;

    // Páginas derivadas devem checar IsReady antes de carregar dados
    protected bool IsReady { get; private set; }

    protected override void OnInitialized()
    {
        if (!AuthService.IsAuthenticated)
        {
            Nav.NavigateTo("/login", replace: true);
            return;
        }
        IsReady = true;
    }
}
