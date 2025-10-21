using Microsoft.AspNetCore.Mvc;
using Pedidos_IA.Application.DTOs.Auth;
using Pedidos_IA.Application.DTOs.Common;
using Pedidos_IA.Application.Interfaces;

namespace Pedidos_IA.Controllers.V1;

[ApiController]
[Route("api/v1/auth")]
[Produces("application/json")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly ILogger<AuthController> _logger;

    public AuthController(IAuthService authService, ILogger<AuthController> logger)
    {
        _authService = authService;
        _logger = logger;
    }

    /// <summary>
    /// Iniciar sesión y obtener token JWT
    /// </summary>
    /// <param name="request">Credenciales de acceso</param>
    /// <returns>Token JWT y fecha de expiración</returns>
    /// <response code="200">Login exitoso</response>
    /// <response code="401">Credenciales inválidas</response>
    [HttpPost("login")]
    [ProducesResponseType(typeof(ApiResponse<LoginResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ApiResponse<LoginResponse>>> Login([FromBody] LoginRequest request)
    {
        try
        {
            var response = await _authService.LoginAsync(request);

            if (response == null)
            {
                _logger.LogWarning("Intento de login fallido para usuario: {Username}", request.Username);
                return Unauthorized(new ProblemDetails
                {
                    Type = "https://tools.ietf.org.html/rfc7235#section-3.1",
                    Title = "Unauthorized",
                    Status = StatusCodes.Status401Unauthorized,
                    Detail = "Usuario o contraseña inválidos",
                    Instance = HttpContext.Request.Path
                });
            }

            _logger.LogInformation("Usuario {Username} inició sesión exitosamente", request.Username);
            return Ok(ApiResponse<LoginResponse>.Ok(response, "Login exitoso"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error en login para usuario: {Username}", request.Username);
            return StatusCode(500, new ProblemDetails
            {
                Type = "https://tools.ietf.org/html/rfc7231#section-6.6.1",
                Title = "Internal Server Error",
                Status = StatusCodes.Status500InternalServerError,
                Detail = "Error interno del servidor",
                Instance = HttpContext.Request.Path
            });
        }
    }
}
