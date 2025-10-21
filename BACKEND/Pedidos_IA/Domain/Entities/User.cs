namespace Pedidos_IA.Domain.Entities;

/// <summary>
/// Entidad de Usuario - Esquema sec.Users
/// </summary>
public class User
{
    public int Id { get; set; }
    public string Username { get; set; } = string.Empty;
    public byte[] PasswordHash { get; set; } = Array.Empty<byte>();
    public string? Role { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Relaciones
    public virtual ICollection<AuditLog> AuditLogs { get; set; } = new List<AuditLog>();
}
