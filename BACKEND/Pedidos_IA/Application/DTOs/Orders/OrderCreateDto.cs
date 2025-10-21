namespace Pedidos_IA.Application.DTOs.Orders;

public class OrderCreateDto
{
    public int CustomerId { get; set; }
    public List<OrderLineCreateDto> Lines { get; set; } = new();
}

public class OrderLineCreateDto
{
    public int ProductId { get; set; }
    public int Qty { get; set; }
    public decimal UnitPrice { get; set; }
}
