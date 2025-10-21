using Microsoft.AspNetCore.Mvc;
using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly IOrderService _orderService;
    private readonly ILogger<OrdersController> _logger;

    public OrdersController(IOrderService orderService, ILogger<OrdersController> logger)
    {
        _orderService = orderService;
        _logger = logger;
    }

    /// <summary>
    /// Crear un nuevo pedido
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<CreateOrderResponseDto>> CreateOrder([FromBody] CreateOrderDto dto)
    {
        try
        {
            var result = await _orderService.CreateOrderAsync(dto);
            return CreatedAtAction(nameof(GetOrderDetails), new { id = result.OrderId }, result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al crear pedido");
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }

    /// <summary>
    /// Agregar línea a un pedido
    /// </summary>
    [HttpPost("lines")]
    public async Task<ActionResult<AddOrderLineResponseDto>> AddOrderLine([FromBody] AddOrderLineDto dto)
    {
        try
        {
            var result = await _orderService.AddOrderLineAsync(dto);
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al agregar línea al pedido");
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }

    /// <summary>
    /// Confirmar un pedido
    /// </summary>
    [HttpPost("{id}/confirm")]
    public async Task<ActionResult<OperationResponseDto>> ConfirmOrder(int id, [FromBody] ConfirmOrderDto dto)
    {
        try
        {
            if (id != dto.OrderId)
            {
                return BadRequest(new { error = "El ID del pedido no coincide" });
            }

            var result = await _orderService.ConfirmOrderAsync(dto);
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al confirmar pedido {OrderId}", id);
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }

    /// <summary>
    /// Anular un pedido
    /// </summary>
    [HttpPost("{id}/cancel")]
    public async Task<ActionResult<OperationResponseDto>> CancelOrder(int id, [FromBody] CancelOrderDto dto)
    {
        try
        {
            if (id != dto.OrderId)
            {
                return BadRequest(new { error = "El ID del pedido no coincide" });
            }

            var result = await _orderService.CancelOrderAsync(dto);
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al anular pedido {OrderId}", id);
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }

    /// <summary>
    /// Obtener detalles de un pedido
    /// </summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<OrderDetailsDto>> GetOrderDetails(int id)
    {
        try
        {
            var result = await _orderService.GetOrderDetailsAsync(id);
            if (result == null)
            {
                return NotFound(new { error = "Pedido no encontrado" });
            }

            return Ok(result);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al obtener detalles del pedido {OrderId}", id);
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }

    /// <summary>
    /// Obtener pedidos por estado
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<IEnumerable<OrderDetailsDto>>> GetOrdersByStatus(
        [FromQuery] OrderStatus? status = null,
        [FromQuery] DateTime? dateFrom = null,
        [FromQuery] DateTime? dateTo = null)
    {
        try
        {
            var result = await _orderService.GetOrdersByStatusAsync(status, dateFrom, dateTo);
            return Ok(result);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al obtener pedidos");
            return StatusCode(500, new { error = "Error interno del servidor" });
        }
    }
}
