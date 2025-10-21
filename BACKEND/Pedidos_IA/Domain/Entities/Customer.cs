namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Cliente - Esquema erp.Customers
/// </summary>
public class Customer
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string TaxId { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Relaciones
    public virtual ICollection<Order> Orders { get; set; } = new List<Order>();
}
