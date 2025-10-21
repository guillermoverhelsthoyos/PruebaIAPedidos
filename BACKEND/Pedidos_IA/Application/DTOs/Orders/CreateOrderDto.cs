namespace Pedidos_IA.Application.DTOs.Orders;

public class CreateOrderDto
{
    public string OrderNumber { get; set; } = string.Empty;
    public int CustomerId { get; set; }
    public int UserId { get; set; }
}

public class CreateOrderResponseDto
{
    public int OrderId { get; set; }
    public string Message { get; set; } = string.Empty;
}
