using Microsoft.EntityFrameworkCore;
using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;
using System.Text.Json;

namespace Pedidos_IA.Application.Services;

public class OrderService : IOrderService
{
    private readonly IUnitOfWork _unitOfWork;

    public OrderService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<CreateOrderResponseDto> CreateOrderAsync(CreateOrderDto dto)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar que el cliente existe y está activo
            var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(dto.CustomerId);
            if (customer == null || !customer.IsActive)
            {
                throw new InvalidOperationException("El cliente no existe o no está activo");
            }

            // Validar que el número de orden no exista
            var existingOrder = await _unitOfWork.Repository<Order>()
                .FirstOrDefaultAsync(o => o.Number == dto.OrderNumber);
            if (existingOrder != null)
            {
                throw new InvalidOperationException("El número de pedido ya existe");
            }

            // Crear el pedido
            var order = new Order
            {
                Number = dto.OrderNumber,
                CustomerId = dto.CustomerId,
                Status = OrderStatus.New,
                CreatedAt = DateTime.UtcNow
            };

            await _unitOfWork.Repository<Order>().AddAsync(order);
            await _unitOfWork.SaveChangesAsync();

            // Registrar en auditoría
            var auditLog = new AuditLog
            {
                UserId = dto.UserId,
                Entity = "Orders",
                EntityId = order.Id,
                Action = "CREATE",
                At = DateTime.UtcNow,
                Payload = JsonSerializer.Serialize(new { dto.OrderNumber, dto.CustomerId })
            };
            await _unitOfWork.Repository<AuditLog>().AddAsync(auditLog);
            await _unitOfWork.SaveChangesAsync();

            await _unitOfWork.CommitAsync();

            return new CreateOrderResponseDto
            {
                OrderId = order.Id,
                Message = "Pedido creado exitosamente"
            };
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    public async Task<AddOrderLineResponseDto> AddOrderLineAsync(AddOrderLineDto dto)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar que el pedido existe y está en estado Nuevo
            var order = await _unitOfWork.Repository<Order>().GetByIdAsync(dto.OrderId);
            if (order == null || order.Status != OrderStatus.New)
            {
                throw new InvalidOperationException("El pedido no existe o no está en estado Nuevo");
            }

            // Validar que el producto existe
            var product = await _unitOfWork.Repository<Product>().GetByIdAsync(dto.ProductId);
            if (product == null)
            {
                throw new InvalidOperationException("El producto no existe");
            }

            // Agregar la línea al pedido
            var orderLine = new OrderLine
            {
                OrderId = dto.OrderId,
                ProductId = dto.ProductId,
                Qty = dto.Qty,
                UnitPrice = product.Price
            };

            await _unitOfWork.Repository<OrderLine>().AddAsync(orderLine);
            await _unitOfWork.SaveChangesAsync();

            // Registrar en auditoría
            var auditLog = new AuditLog
            {
                UserId = dto.UserId,
                Entity = "OrderLines",
                EntityId = orderLine.Id,
                Action = "CREATE",
                At = DateTime.UtcNow,
                Payload = JsonSerializer.Serialize(new { dto.OrderId, dto.ProductId, dto.Qty, product.Price })
            };
            await _unitOfWork.Repository<AuditLog>().AddAsync(auditLog);
            await _unitOfWork.SaveChangesAsync();

            await _unitOfWork.CommitAsync();

            return new AddOrderLineResponseDto
            {
                OrderLineId = orderLine.Id,
                Message = "Línea agregada exitosamente"
            };
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    public async Task<OperationResponseDto> ConfirmOrderAsync(ConfirmOrderDto dto)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar que el pedido existe y está en estado Nuevo
            var order = await _unitOfWork.Repository<Order>()
                .FirstOrDefaultAsync(o => o.Id == dto.OrderId);
            
            if (order == null || order.Status != OrderStatus.New)
            {
                throw new InvalidOperationException("El pedido no existe o no está en estado Nuevo");
            }

            // Obtener las líneas del pedido
            var orderLines = await _unitOfWork.Repository<OrderLine>()
                .FindAsync(ol => ol.OrderId == dto.OrderId);
            
            var linesList = orderLines.ToList();
            if (!linesList.Any())
            {
                throw new InvalidOperationException("El pedido no tiene líneas de detalle");
            }

            // Validar disponibilidad de stock y reservar
            foreach (var line in linesList)
            {
                var stock = await _unitOfWork.Repository<Stock>()
                    .FirstOrDefaultAsync(s => s.ProductId == line.ProductId);

                if (stock == null || stock.Available < line.Qty)
                {
                    throw new InvalidOperationException($"Stock insuficiente para el producto ID {line.ProductId}");
                }

                stock.Reserved += line.Qty;
                _unitOfWork.Repository<Stock>().Update(stock);
            }

            // Cambiar el estado del pedido a Confirmado
            order.Status = OrderStatus.Confirmed;
            order.ConfirmedAt = DateTime.UtcNow;
            _unitOfWork.Repository<Order>().Update(order);

            await _unitOfWork.SaveChangesAsync();

            // Registrar en auditoría
            var auditLog = new AuditLog
            {
                UserId = dto.UserId,
                Entity = "Orders",
                EntityId = dto.OrderId,
                Action = "CONFIRM",
                At = DateTime.UtcNow,
                Payload = JsonSerializer.Serialize(new { dto.OrderId, ConfirmedAt = order.ConfirmedAt })
            };
            await _unitOfWork.Repository<AuditLog>().AddAsync(auditLog);
            await _unitOfWork.SaveChangesAsync();

            await _unitOfWork.CommitAsync();

            return new OperationResponseDto
            {
                Success = true,
                Message = "Pedido confirmado exitosamente"
            };
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    public async Task<OperationResponseDto> CancelOrderAsync(CancelOrderDto dto)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar que el pedido existe
            var order = await _unitOfWork.Repository<Order>().GetByIdAsync(dto.OrderId);
            if (order == null)
            {
                throw new InvalidOperationException("El pedido no existe");
            }

            if (order.Status == OrderStatus.Canceled)
            {
                throw new InvalidOperationException("El pedido ya está anulado");
            }

            // Si el pedido está confirmado, liberar el stock reservado
            if (order.Status == OrderStatus.Confirmed)
            {
                var orderLines = await _unitOfWork.Repository<OrderLine>()
                    .FindAsync(ol => ol.OrderId == dto.OrderId);

                foreach (var line in orderLines)
                {
                    var stock = await _unitOfWork.Repository<Stock>()
                        .FirstOrDefaultAsync(s => s.ProductId == line.ProductId);

                    if (stock != null)
                    {
                        stock.Reserved -= line.Qty;
                        _unitOfWork.Repository<Stock>().Update(stock);
                    }
                }
            }

            // Cambiar el estado del pedido a Anulado
            order.Status = OrderStatus.Canceled;
            order.CanceledAt = DateTime.UtcNow;
            _unitOfWork.Repository<Order>().Update(order);

            await _unitOfWork.SaveChangesAsync();

            // Registrar en auditoría
            var auditLog = new AuditLog
            {
                UserId = dto.UserId,
                Entity = "Orders",
                EntityId = dto.OrderId,
                Action = "CANCEL",
                At = DateTime.UtcNow,
                Payload = JsonSerializer.Serialize(new { dto.OrderId, dto.Reason, CanceledAt = order.CanceledAt })
            };
            await _unitOfWork.Repository<AuditLog>().AddAsync(auditLog);
            await _unitOfWork.SaveChangesAsync();

            await _unitOfWork.CommitAsync();

            return new OperationResponseDto
            {
                Success = true,
                Message = "Pedido anulado exitosamente"
            };
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    public async Task<OrderDetailsDto?> GetOrderDetailsAsync(int orderId)
    {
        var order = await _unitOfWork.Repository<Order>().GetByIdAsync(orderId);
        if (order == null) return null;

        var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(order.CustomerId);
        var orderLines = await _unitOfWork.Repository<OrderLine>()
            .FindAsync(ol => ol.OrderId == orderId);

        var lines = new List<OrderLineDetailsDto>();
        foreach (var line in orderLines)
        {
            var product = await _unitOfWork.Repository<Product>().GetByIdAsync(line.ProductId);
            if (product != null)
            {
                lines.Add(new OrderLineDetailsDto
                {
                    Id = line.Id,
                    ProductId = line.ProductId,
                    ProductSku = product.Sku,
                    ProductName = product.Name,
                    Quantity = line.Qty,
                    UnitPrice = line.UnitPrice,
                    LineTotal = line.LineTotal
                });
            }
        }

        return new OrderDetailsDto
        {
            Id = order.Id,
            OrderNumber = order.Number,
            CustomerId = order.CustomerId,
            CustomerName = customer?.Name ?? "",
            CustomerTaxId = customer?.TaxId ?? "",
            Status = order.Status,
            StatusDescription = GetStatusDescription(order.Status),
            CreatedAt = order.CreatedAt,
            ConfirmedAt = order.ConfirmedAt,
            CanceledAt = order.CanceledAt,
            TotalAmount = lines.Sum(l => l.LineTotal),
            Lines = lines
        };
    }

    public async Task<IEnumerable<OrderDetailsDto>> GetOrdersByStatusAsync(OrderStatus? status, DateTime? dateFrom, DateTime? dateTo)
    {
        var orders = await _unitOfWork.Repository<Order>().GetAllAsync();
        
        var filtered = orders.Where(o =>
            (!status.HasValue || o.Status == status.Value) &&
            (!dateFrom.HasValue || o.CreatedAt >= dateFrom.Value) &&
            (!dateTo.HasValue || o.CreatedAt <= dateTo.Value)
        );

        var result = new List<OrderDetailsDto>();
        foreach (var order in filtered)
        {
            var detail = await GetOrderDetailsAsync(order.Id);
            if (detail != null)
            {
                result.Add(detail);
            }
        }

        return result.OrderByDescending(o => o.CreatedAt);
    }

    private string GetStatusDescription(OrderStatus status)
    {
        return status switch
        {
            OrderStatus.New => "Nuevo",
            OrderStatus.Confirmed => "Confirmado",
            OrderStatus.Canceled => "Anulado",
            _ => "Desconocido"
        };
    }
}
