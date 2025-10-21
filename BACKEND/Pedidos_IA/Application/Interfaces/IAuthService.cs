using Pedidos_IA.Application.DTOs.Auth;

namespace Pedidos_IA.Application.Interfaces;

public interface IAuthService
{
    Task<LoginResponse?> LoginAsync(LoginRequest request);
    string GenerateJwtToken(string username, string? role, int userId);
}
