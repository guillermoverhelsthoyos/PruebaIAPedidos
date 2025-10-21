using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Application.Interfaces;

public interface IOrderService
{
    Task<CreateOrderResponseDto> CreateOrderAsync(CreateOrderDto dto);
    Task<AddOrderLineResponseDto> AddOrderLineAsync(AddOrderLineDto dto);
    Task<OperationResponseDto> ConfirmOrderAsync(ConfirmOrderDto dto);
    Task<OperationResponseDto> CancelOrderAsync(CancelOrderDto dto);
    Task<OrderDetailsDto?> GetOrderDetailsAsync(int orderId);
    Task<IEnumerable<OrderDetailsDto>> GetOrdersByStatusAsync(OrderStatus? status, DateTime? dateFrom, DateTime? dateTo);
}
