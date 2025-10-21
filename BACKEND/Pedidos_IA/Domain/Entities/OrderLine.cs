namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Línea de Pedido - Esquema erp.OrderLines
/// </summary>
public class OrderLine
{
    public int Id { get; set; }
    public int OrderId { get; set; }
    public int ProductId { get; set; }
    public int Qty { get; set; }
    public decimal UnitPrice { get; set; }

    // Propiedad calculada
    public decimal LineTotal => Qty * UnitPrice;

    // Relaciones
    public virtual Order Order { get; set; } = null!;
    public virtual Product Product { get; set; } = null!;
}
