using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Pedidos_IA.Application.DTOs.Common;
using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Application.Services;
using Pedidos_IA.Domain.Entities;
using System.Security.Claims;

namespace Pedidos_IA.Controllers.V1;

[ApiController]
[Route("api/v1/orders")]
[Authorize]
[Produces("application/json")]
public class OrdersV1Controller : ControllerBase
{
    private readonly OrderServiceV2 _orderService;
    private readonly ILogger<OrdersV1Controller> _logger;

    public OrdersV1Controller(OrderServiceV2 orderService, ILogger<OrdersV1Controller> logger)
    {
        _orderService = orderService;
        _logger = logger;
    }

    /// <summary>
    /// Obtener lista de pedidos con paginación y filtros
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<PagedResult<OrderDto>>), StatusCodes.Status200OK)]
    public async Task<ActionResult<ApiResponse<PagedResult<OrderDto>>>> GetOrders(
        [FromQuery] int? status = null,
        [FromQuery] DateTime? from = null,
        [FromQuery] DateTime? to = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10)
    {
        try
        {
            OrderStatus? orderStatus = status.HasValue ? (OrderStatus)status.Value : null;
            var result = await _orderService.GetOrdersAsync(orderStatus, from, to, page, pageSize);

            // Agregar header X-Total-Count
            Response.Headers.Append("X-Total-Count", result.Total.ToString());
            Response.Headers.Append("Access-Control-Expose-Headers", "X-Total-Count");

            return Ok(ApiResponse<PagedResult<OrderDto>>.Ok(result));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al obtener pedidos");
            return StatusCode(500, CreateProblemDetails("Error al obtener pedidos", ex.Message));
        }
    }

    /// <summary>
    /// Obtener detalles de un pedido específico
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<OrderDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ApiResponse<OrderDto>>> GetOrder(int id)
    {
        try
        {
            var order = await _orderService.GetOrderByIdAsync(id);
            if (order == null)
            {
                return NotFound(CreateProblemDetails("Pedido no encontrado", $"No existe pedido con ID {id}", 404));
            }

            return Ok(ApiResponse<OrderDto>.Ok(order));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al obtener pedido {OrderId}", id);
            return StatusCode(500, CreateProblemDetails("Error al obtener pedido", ex.Message));
        }
    }

    /// <summary>
    /// Crear un nuevo pedido (estado inicial: Nuevo)
    /// </summary>
    [HttpPost]
    [ProducesResponseType(typeof(ApiResponse<OrderDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<ApiResponse<OrderDto>>> CreateOrder([FromBody] OrderCreateDto dto)
    {
        try
        {
            var userId = GetUserId();
            var order = await _orderService.CreateOrderAsync(dto, userId);

            return CreatedAtAction(nameof(GetOrder), new { id = order.Id },
                ApiResponse<OrderDto>.Ok(order, "Pedido creado exitosamente"));
        }
        catch (InvalidOperationException ex)
        {
            _logger.LogWarning(ex, "Validación fallida al crear pedido");
            return BadRequest(CreateProblemDetails("Validación fallida", ex.Message, 400));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al crear pedido");
            return StatusCode(500, CreateProblemDetails("Error al crear pedido", ex.Message));
        }
    }

    /// <summary>
    /// Actualizar un pedido existente (solo si está en estado Nuevo)
    /// </summary>
    [HttpPut("{id}")]
    [ProducesResponseType(typeof(ApiResponse<OrderDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ApiResponse<OrderDto>>> UpdateOrder(int id, [FromBody] OrderUpdateDto dto)
    {
        try
        {
            var userId = GetUserId();
            var order = await _orderService.UpdateOrderAsync(id, dto, userId);

            return Ok(ApiResponse<OrderDto>.Ok(order, "Pedido actualizado exitosamente"));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("no existe"))
        {
            return NotFound(CreateProblemDetails("Pedido no encontrado", ex.Message, 404));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("Conflicto de concurrencia"))
        {
            return Conflict(CreateProblemDetails("Conflicto de concurrencia", ex.Message, 409));
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(CreateProblemDetails("Operación no permitida", ex.Message, 409));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al actualizar pedido {OrderId}", id);
            return StatusCode(500, CreateProblemDetails("Error al actualizar pedido", ex.Message));
        }
    }

    /// <summary>
    /// Confirmar pedido (reserva stock, pasa a estado Confirmado)
    /// </summary>
    [HttpPost("{id}/confirm")]
    [ProducesResponseType(typeof(ApiResponse<OrderDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ApiResponse<OrderDto>>> ConfirmOrder(int id)
    {
        try
        {
            var userId = GetUserId();
            var order = await _orderService.ConfirmOrderAsync(id, userId);

            return Ok(ApiResponse<OrderDto>.Ok(order, "Pedido confirmado exitosamente"));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("no existe"))
        {
            return NotFound(CreateProblemDetails("Pedido no encontrado", ex.Message, 404));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("Stock insuficiente"))
        {
            return Conflict(CreateProblemDetails("Stock insuficiente", ex.Message, 409));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("Conflicto de concurrencia"))
        {
            return Conflict(CreateProblemDetails("Conflicto de concurrencia", ex.Message, 409));
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(CreateProblemDetails("Operación no permitida", ex.Message, 409));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al confirmar pedido {OrderId}", id);
            return StatusCode(500, CreateProblemDetails("Error al confirmar pedido", ex.Message));
        }
    }

    /// <summary>
    /// Anular pedido (libera stock reservado, pasa a estado Anulado)
    /// </summary>
    [HttpPost("{id}/cancel")]
    [ProducesResponseType(typeof(ApiResponse<OrderDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ApiResponse<OrderDto>>> CancelOrder(int id)
    {
        try
        {
            var userId = GetUserId();
            var order = await _orderService.CancelOrderAsync(id, userId);

            return Ok(ApiResponse<OrderDto>.Ok(order, "Pedido anulado exitosamente"));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("no existe"))
        {
            return NotFound(CreateProblemDetails("Pedido no encontrado", ex.Message, 404));
        }
        catch (InvalidOperationException ex) when (ex.Message.Contains("Conflicto de concurrencia"))
        {
            return Conflict(CreateProblemDetails("Conflicto de concurrencia", ex.Message, 409));
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(CreateProblemDetails("Operación no permitida", ex.Message, 409));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al anular pedido {OrderId}", id);
            return StatusCode(500, CreateProblemDetails("Error al anular pedido", ex.Message));
        }
    }

    private int GetUserId()
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        return int.TryParse(userIdClaim, out var userId) ? userId : 0;
    }

    private ProblemDetails CreateProblemDetails(string title, string detail, int status = 500)
    {
        return new ProblemDetails
        {
            Type = $"https://httpstatuses.com/{status}",
            Title = title,
            Status = status,
            Detail = detail,
            Instance = HttpContext.Request.Path,
            Extensions = { ["traceId"] = HttpContext.TraceIdentifier }
        };
    }
}
