namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Auditoría - Esquema erp.AuditLog
/// </summary>
public class AuditLog
{
    public long Id { get; set; }
    public int? UserId { get; set; }
    public string? Entity { get; set; }
    public int? EntityId { get; set; }
    public string? Action { get; set; }
    public DateTime At { get; set; } = DateTime.UtcNow;
    public string? Payload { get; set; }

    // Relaciones
    public virtual User? User { get; set; }
}
