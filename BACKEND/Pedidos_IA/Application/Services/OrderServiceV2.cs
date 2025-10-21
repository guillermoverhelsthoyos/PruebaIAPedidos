using AutoMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Pedidos_IA.Application.DTOs.Common;
using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;
using System.Text.Json;

namespace Pedidos_IA.Application.Services;

public class OrderServiceV2
{
    private readonly IUnitOfWork _unitOfWork;
    private readonly IMapper _mapper;
    private readonly ILogger<OrderServiceV2> _logger;

    public OrderServiceV2(IUnitOfWork unitOfWork, IMapper mapper, ILogger<OrderServiceV2> logger)
    {
        _unitOfWork = unitOfWork;
        _mapper = mapper;
        _logger = logger;
    }

    /// <summary>
    /// Obtener pedidos con paginación y filtros
    /// </summary>
    public async Task<PagedResult<OrderDto>> GetOrdersAsync(
        OrderStatus? status, DateTime? from, DateTime? to, int page = 1, int pageSize = 10)
    {
        var query = _unitOfWork.Repository<Order>().GetAllAsync();
        var orders = await query;

        // Aplicar filtros
        var filtered = orders.Where(o =>
            (!status.HasValue || o.Status == status.Value) &&
            (!from.HasValue || o.CreatedAt >= from.Value) &&
            (!to.HasValue || o.CreatedAt <= to.Value)
        ).OrderByDescending(o => o.CreatedAt);

        var total = filtered.Count();
        var items = filtered
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToList();

        // Cargar relaciones
        foreach (var order in items)
        {
            var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(order.CustomerId);
            order.Customer = customer!;

            var lines = await _unitOfWork.Repository<OrderLine>()
                .FindAsync(ol => ol.OrderId == order.Id);
            order.OrderLines = lines.ToList();

            foreach (var line in order.OrderLines)
            {
                var product = await _unitOfWork.Repository<Product>().GetByIdAsync(line.ProductId);
                line.Product = product!;
            }
        }

        var dtos = _mapper.Map<List<OrderDto>>(items);

        return new PagedResult<OrderDto>
        {
            Items = dtos,
            Page = page,
            PageSize = pageSize,
            Total = total
        };
    }

    /// <summary>
    /// Obtener pedido por ID
    /// </summary>
    public async Task<OrderDto?> GetOrderByIdAsync(int id)
    {
        var order = await _unitOfWork.Repository<Order>().GetByIdAsync(id);
        if (order == null) return null;

        // Cargar relaciones
        var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(order.CustomerId);
        order.Customer = customer!;

        var lines = await _unitOfWork.Repository<OrderLine>()
            .FindAsync(ol => ol.OrderId == order.Id);
        order.OrderLines = lines.ToList();

        foreach (var line in order.OrderLines)
        {
            var product = await _unitOfWork.Repository<Product>().GetByIdAsync(line.ProductId);
            line.Product = product!;
        }

        return _mapper.Map<OrderDto>(order);
    }

    /// <summary>
    /// Crear pedido (estado inicial: Nuevo)
    /// </summary>
    public async Task<OrderDto> CreateOrderAsync(OrderCreateDto dto, int userId)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar cliente activo
            var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(dto.CustomerId);
            if (customer == null || !customer.IsActive)
            {
                throw new InvalidOperationException("El cliente no existe o no está activo");
            }

            // Validar productos
            foreach (var line in dto.Lines)
            {
                var product = await _unitOfWork.Repository<Product>().GetByIdAsync(line.ProductId);
                if (product == null)
                {
                    throw new InvalidOperationException($"El producto {line.ProductId} no existe");
                }
            }

            // Generar número de pedido
            var orderNumber = await GenerateOrderNumberAsync();

            // Crear pedido
            var order = new Order
            {
                Number = orderNumber,
                CustomerId = dto.CustomerId,
                Status = OrderStatus.New,
                CreatedAt = DateTime.UtcNow
            };

            await _unitOfWork.Repository<Order>().AddAsync(order);
            await _unitOfWork.SaveChangesAsync();

            // Crear líneas (LineTotal calculado en servidor)
            foreach (var lineDto in dto.Lines)
            {
                var line = new OrderLine
                {
                    OrderId = order.Id,
                    ProductId = lineDto.ProductId,
                    Qty = lineDto.Qty,
                    UnitPrice = lineDto.UnitPrice
                };

                await _unitOfWork.Repository<OrderLine>().AddAsync(line);
            }

            await _unitOfWork.SaveChangesAsync();

            // Auditoría
            await LogAuditAsync(userId, "Orders", order.Id, "CREATE",
                JsonSerializer.Serialize(new { orderNumber, dto.CustomerId, LineCount = dto.Lines.Count }));

            await _unitOfWork.CommitAsync();

            return (await GetOrderByIdAsync(order.Id))!;
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    /// <summary>
    /// Actualizar pedido (solo si está en estado Nuevo)
    /// </summary>
    public async Task<OrderDto> UpdateOrderAsync(int id, OrderUpdateDto dto, int userId)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            var order = await _unitOfWork.Repository<Order>().GetByIdAsync(id);
            if (order == null)
            {
                throw new InvalidOperationException("El pedido no existe");
            }

            if (order.Status != OrderStatus.New)
            {
                throw new InvalidOperationException("Solo se pueden editar pedidos en estado Nuevo");
            }

            // Validar cliente activo
            var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(dto.CustomerId);
            if (customer == null || !customer.IsActive)
            {
                throw new InvalidOperationException("El cliente no existe o no está activo");
            }

            // Actualizar pedido
            order.CustomerId = dto.CustomerId;
            _unitOfWork.Repository<Order>().Update(order);

            // Eliminar líneas existentes
            var existingLines = await _unitOfWork.Repository<OrderLine>()
                .FindAsync(ol => ol.OrderId == id);
            foreach (var line in existingLines)
            {
                _unitOfWork.Repository<OrderLine>().Remove(line);
            }

            // Crear nuevas líneas
            foreach (var lineDto in dto.Lines)
            {
                var line = new OrderLine
                {
                    OrderId = order.Id,
                    ProductId = lineDto.ProductId,
                    Qty = lineDto.Qty,
                    UnitPrice = lineDto.UnitPrice
                };

                await _unitOfWork.Repository<OrderLine>().AddAsync(line);
            }

            await _unitOfWork.SaveChangesAsync();

            // Auditoría
            await LogAuditAsync(userId, "Orders", order.Id, "UPDATE",
                JsonSerializer.Serialize(new { dto.CustomerId, LineCount = dto.Lines.Count }));

            await _unitOfWork.CommitAsync();

            return (await GetOrderByIdAsync(order.Id))!;
        }
        catch (DbUpdateConcurrencyException)
        {
            await _unitOfWork.RollbackAsync();
            throw new InvalidOperationException("Conflicto de concurrencia. El pedido fue modificado por otro usuario.");
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    /// <summary>
    /// Confirmar pedido (reserva stock, pasa a Confirmado) - IDEMPOTENTE
    /// </summary>
    public async Task<OrderDto> ConfirmOrderAsync(int id, int userId)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            var order = await _unitOfWork.Repository<Order>().GetByIdAsync(id);
            if (order == null)
            {
                throw new InvalidOperationException("El pedido no existe");
            }

            // IDEMPOTENCIA: Si ya está confirmado, retornar sin error
            if (order.Status == OrderStatus.Confirmed)
            {
                _logger.LogInformation("Pedido {OrderId} ya estaba confirmado. Operación idempotente.", id);
                await _unitOfWork.RollbackAsync();
                return (await GetOrderByIdAsync(id))!;
            }

            if (order.Status != OrderStatus.New)
            {
                throw new InvalidOperationException($"Solo se pueden confirmar pedidos en estado Nuevo. Estado actual: {order.Status}");
            }

            // Obtener líneas
            var lines = await _unitOfWork.Repository<OrderLine>()
                .FindAsync(ol => ol.OrderId == id);
            var linesList = lines.ToList();

            if (!linesList.Any())
            {
                throw new InvalidOperationException("El pedido no tiene líneas");
            }

            // Validar y reservar stock con concurrencia optimista
            foreach (var line in linesList)
            {
                var stock = await _unitOfWork.Repository<Stock>()
                    .FirstOrDefaultAsync(s => s.ProductId == line.ProductId);

                if (stock == null)
                {
                    throw new InvalidOperationException($"No hay stock registrado para el producto {line.ProductId}");
                }

                var available = stock.OnHand - stock.Reserved;
                if (available < line.Qty)
                {
                    var product = await _unitOfWork.Repository<Product>().GetByIdAsync(line.ProductId);
                    throw new InvalidOperationException(
                        $"Stock insuficiente para {product?.Name ?? line.ProductId.ToString()}. " +
                        $"Disponible: {available}, Requerido: {line.Qty}");
                }

                // Reservar stock
                stock.Reserved += line.Qty;
                _unitOfWork.Repository<Stock>().Update(stock);
            }

            // Confirmar pedido
            order.Status = OrderStatus.Confirmed;
            order.ConfirmedAt = DateTime.UtcNow;
            _unitOfWork.Repository<Order>().Update(order);

            await _unitOfWork.SaveChangesAsync();

            // Auditoría
            await LogAuditAsync(userId, "Orders", order.Id, "CONFIRM",
                JsonSerializer.Serialize(new { ConfirmedAt = order.ConfirmedAt }));

            await _unitOfWork.CommitAsync();

            _logger.LogInformation("Pedido {OrderId} confirmado exitosamente", id);
            return (await GetOrderByIdAsync(id))!;
        }
        catch (DbUpdateConcurrencyException)
        {
            await _unitOfWork.RollbackAsync();
            _logger.LogWarning("Conflicto de concurrencia al confirmar pedido {OrderId}", id);
            throw new InvalidOperationException("Conflicto de concurrencia. El stock fue modificado por otro proceso.");
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    /// <summary>
    /// Anular pedido (libera stock, pasa a Anulado) - IDEMPOTENTE
    /// </summary>
    public async Task<OrderDto> CancelOrderAsync(int id, int userId)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            var order = await _unitOfWork.Repository<Order>().GetByIdAsync(id);
            if (order == null)
            {
                throw new InvalidOperationException("El pedido no existe");
            }

            // IDEMPOTENCIA: Si ya está anulado, retornar sin error
            if (order.Status == OrderStatus.Canceled)
            {
                _logger.LogInformation("Pedido {OrderId} ya estaba anulado. Operación idempotente.", id);
                await _unitOfWork.RollbackAsync();
                return (await GetOrderByIdAsync(id))!;
            }

            if (order.Status != OrderStatus.Confirmed)
            {
                throw new InvalidOperationException($"Solo se pueden anular pedidos Confirmados. Estado actual: {order.Status}");
            }

            // Liberar stock reservado
            var lines = await _unitOfWork.Repository<OrderLine>()
                .FindAsync(ol => ol.OrderId == id);

            foreach (var line in lines)
            {
                var stock = await _unitOfWork.Repository<Stock>()
                    .FirstOrDefaultAsync(s => s.ProductId == line.ProductId);

                if (stock != null)
                {
                    stock.Reserved -= line.Qty;
                    if (stock.Reserved < 0) stock.Reserved = 0; // Seguridad

                    _unitOfWork.Repository<Stock>().Update(stock);
                }
            }

            // Anular pedido
            order.Status = OrderStatus.Canceled;
            order.CanceledAt = DateTime.UtcNow;
            _unitOfWork.Repository<Order>().Update(order);

            await _unitOfWork.SaveChangesAsync();

            // Auditoría
            await LogAuditAsync(userId, "Orders", order.Id, "CANCEL",
                JsonSerializer.Serialize(new { CanceledAt = order.CanceledAt }));

            await _unitOfWork.CommitAsync();

            _logger.LogInformation("Pedido {OrderId} anulado exitosamente", id);
            return (await GetOrderByIdAsync(id))!;
        }
        catch (DbUpdateConcurrencyException)
        {
            await _unitOfWork.RollbackAsync();
            _logger.LogWarning("Conflicto de concurrencia al anular pedido {OrderId}", id);
            throw new InvalidOperationException("Conflicto de concurrencia. El stock fue modificado por otro proceso.");
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    private async Task<string> GenerateOrderNumberAsync()
    {
        var now = DateTime.UtcNow;
        var prefix = $"ORD-{now:yyyyMMdd}";
        var count = (await _unitOfWork.Repository<Order>()
            .FindAsync(o => o.Number.StartsWith(prefix))).Count();
        return $"{prefix}-{(count + 1):D4}";
    }

    private async Task LogAuditAsync(int userId, string entity, int entityId, string action, string payload)
    {
        var audit = new AuditLog
        {
            UserId = userId,
            Entity = entity,
            EntityId = entityId,
            Action = action,
            At = DateTime.UtcNow,
            Payload = payload
        };

        await _unitOfWork.Repository<AuditLog>().AddAsync(audit);
        await _unitOfWork.SaveChangesAsync();
    }
}
