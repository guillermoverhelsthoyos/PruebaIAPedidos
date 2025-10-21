namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Pedido - Esquema erp.Orders
/// </summary>
public class Order
{
    public int Id { get; set; }
    public string Number { get; set; } = string.Empty;
    public int CustomerId { get; set; }
    public OrderStatus Status { get; set; } = OrderStatus.New;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ConfirmedAt { get; set; }
    public DateTime? CanceledAt { get; set; }
    public byte[] RowVersion { get; set; } = Array.Empty<byte>();

    // Relaciones
    public virtual Customer Customer { get; set; } = null!;
    public virtual ICollection<OrderLine> OrderLines { get; set; } = new List<OrderLine>();

    // Propiedad calculada
    public decimal TotalAmount => OrderLines?.Sum(ol => ol.LineTotal) ?? 0;
}

/// <summary>
/// Estados del pedido: 0 = Nuevo, 1 = Confirmado, 2 = Anulado
/// </summary>
public enum OrderStatus : byte
{
    New = 0,
    Confirmed = 1,
    Canceled = 2
}
