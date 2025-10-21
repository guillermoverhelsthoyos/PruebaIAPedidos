namespace Pedidos_IA.Application.DTOs.Orders;

public class ConfirmOrderDto
{
    public int OrderId { get; set; }
    public int UserId { get; set; }
}

public class CancelOrderDto
{
    public int OrderId { get; set; }
    public int UserId { get; set; }
    public string Reason { get; set; } = string.Empty;
}

public class OperationResponseDto
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
}
