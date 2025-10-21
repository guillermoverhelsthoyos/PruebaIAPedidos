using Microsoft.EntityFrameworkCore;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Infrastructure.Data;

public class ErpDbContext : DbContext
{
    public ErpDbContext(DbContextOptions<ErpDbContext> options) : base(options)
    {
    }

    // DbSets
    public DbSet<User> Users { get; set; } = null!;
    public DbSet<Customer> Customers { get; set; } = null!;
    public DbSet<Product> Products { get; set; } = null!;
    public DbSet<Stock> Stocks { get; set; } = null!;
    public DbSet<Order> Orders { get; set; } = null!;
    public DbSet<OrderLine> OrderLines { get; set; } = null!;
    public DbSet<AuditLog> AuditLogs { get; set; } = null!;

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Configuración de esquemas y tablas
        ConfigureSecSchema(modelBuilder);
        ConfigureErpSchema(modelBuilder);
    }

    private void ConfigureSecSchema(ModelBuilder modelBuilder)
    {
        // Tabla: sec.Users
        modelBuilder.Entity<User>(entity =>
        {
            entity.ToTable("Users", "sec");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.Username).HasMaxLength(80).IsRequired();
            entity.HasIndex(e => e.Username).IsUnique();
            entity.Property(e => e.PasswordHash).HasMaxLength(256).IsRequired();
            entity.Property(e => e.Role).HasMaxLength(40);
            entity.Property(e => e.IsActive).IsRequired().HasDefaultValue(true);
            entity.Property(e => e.CreatedAt).IsRequired().HasDefaultValueSql("SYSUTCDATETIME()");
        });
    }

    private void ConfigureErpSchema(ModelBuilder modelBuilder)
    {
        // Tabla: erp.Customers
        modelBuilder.Entity<Customer>(entity =>
        {
            entity.ToTable("Customers", "erp");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.Name).HasMaxLength(120).IsRequired();
            entity.Property(e => e.TaxId).HasMaxLength(32).IsRequired();
            entity.HasIndex(e => e.TaxId).IsUnique();
            entity.Property(e => e.IsActive).IsRequired().HasDefaultValue(true);
            entity.Property(e => e.CreatedAt).IsRequired().HasDefaultValueSql("SYSUTCDATETIME()");
        });

        // Tabla: erp.Products
        modelBuilder.Entity<Product>(entity =>
        {
            entity.ToTable("Products", "erp");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.Sku).HasMaxLength(40).IsRequired();
            entity.HasIndex(e => e.Sku).IsUnique();
            entity.Property(e => e.Name).HasMaxLength(120).IsRequired();
            entity.Property(e => e.Price).HasColumnType("decimal(18,2)").IsRequired();
            entity.Property(e => e.CreatedAt).IsRequired().HasDefaultValueSql("SYSUTCDATETIME()");
        });

        // Tabla: erp.Stocks
        modelBuilder.Entity<Stock>(entity =>
        {
            entity.ToTable("Stocks", "erp");
            entity.HasKey(e => e.ProductId);
            entity.Property(e => e.OnHand).IsRequired();
            entity.Property(e => e.Reserved).IsRequired();
            entity.Property(e => e.RowVersion)
                .IsRowVersion()
                .IsConcurrencyToken();

            // Relación con Product
            entity.HasOne(e => e.Product)
                .WithOne(p => p.Stock)
                .HasForeignKey<Stock>(e => e.ProductId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // Tabla: erp.Orders
        modelBuilder.Entity<Order>(entity =>
        {
            entity.ToTable("Orders", "erp");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.Number).HasMaxLength(30).IsRequired();
            entity.HasIndex(e => e.Number).IsUnique();
            entity.Property(e => e.CustomerId).IsRequired();
            entity.Property(e => e.Status).IsRequired();
            entity.Property(e => e.CreatedAt).IsRequired().HasDefaultValueSql("SYSUTCDATETIME()");
            entity.Property(e => e.RowVersion)
                .IsRowVersion()
                .IsConcurrencyToken();

            // Relación con Customer
            entity.HasOne(e => e.Customer)
                .WithMany(c => c.Orders)
                .HasForeignKey(e => e.CustomerId)
                .OnDelete(DeleteBehavior.Restrict);

            // Índices adicionales
            entity.HasIndex(e => e.CustomerId);
            entity.HasIndex(e => e.Status);
        });

        // Tabla: erp.OrderLines
        modelBuilder.Entity<OrderLine>(entity =>
        {
            entity.ToTable("OrderLines", "erp");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.OrderId).IsRequired();
            entity.Property(e => e.ProductId).IsRequired();
            entity.Property(e => e.Qty).IsRequired();
            entity.Property(e => e.UnitPrice).HasColumnType("decimal(18,2)").IsRequired();

            // Ignorar la propiedad calculada LineTotal (se calcula en la aplicación)
            entity.Ignore(e => e.LineTotal);

            // Relación con Order
            entity.HasOne(e => e.Order)
                .WithMany(o => o.OrderLines)
                .HasForeignKey(e => e.OrderId)
                .OnDelete(DeleteBehavior.Cascade);

            // Relación con Product
            entity.HasOne(e => e.Product)
                .WithMany(p => p.OrderLines)
                .HasForeignKey(e => e.ProductId)
                .OnDelete(DeleteBehavior.Restrict);

            // Índices adicionales
            entity.HasIndex(e => e.OrderId);
            entity.HasIndex(e => e.ProductId);
        });

        // Tabla: erp.AuditLog
        modelBuilder.Entity<AuditLog>(entity =>
        {
            entity.ToTable("AuditLog", "erp");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Id).UseIdentityColumn();
            entity.Property(e => e.Entity).HasMaxLength(40);
            entity.Property(e => e.Action).HasMaxLength(30);
            entity.Property(e => e.At).IsRequired().HasDefaultValueSql("SYSUTCDATETIME()");

            // Relación con User
            entity.HasOne(e => e.User)
                .WithMany(u => u.AuditLogs)
                .HasForeignKey(e => e.UserId)
                .OnDelete(DeleteBehavior.SetNull);

            // Índices adicionales
            entity.HasIndex(e => e.UserId);
            entity.HasIndex(e => new { e.Entity, e.EntityId });
        });
    }
}
