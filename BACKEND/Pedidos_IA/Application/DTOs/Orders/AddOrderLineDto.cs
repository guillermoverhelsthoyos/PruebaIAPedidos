namespace Pedidos_IA.Application.DTOs.Orders;

public class AddOrderLineDto
{
    public int OrderId { get; set; }
    public int ProductId { get; set; }
    public int Qty { get; set; }
    public int UserId { get; set; }
}

public class AddOrderLineResponseDto
{
    public int OrderLineId { get; set; }
    public string Message { get; set; } = string.Empty;
}
