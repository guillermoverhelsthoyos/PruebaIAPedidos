namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Stock - Esquema erp.Stocks
/// </summary>
public class Stock
{
    public int ProductId { get; set; }
    public int OnHand { get; set; }
    public int Reserved { get; set; }
    public byte[] RowVersion { get; set; } = Array.Empty<byte>();

    // Propiedad calculada
    public int Available => OnHand - Reserved;

    // Relaciones
    public virtual Product Product { get; set; } = null!;
}
