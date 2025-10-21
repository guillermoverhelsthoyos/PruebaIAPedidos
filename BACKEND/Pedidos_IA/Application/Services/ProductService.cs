using Pedidos_IA.Application.DTOs.Products;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Application.Services;

public class ProductService : IProductService
{
    private readonly IUnitOfWork _unitOfWork;

    public ProductService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<IEnumerable<ProductDto>> GetAllProductsAsync()
    {
        var products = await _unitOfWork.Repository<Product>().GetAllAsync();
        var result = new List<ProductDto>();

        foreach (var product in products)
        {
            var stock = await _unitOfWork.Repository<Stock>()
                .FirstOrDefaultAsync(s => s.ProductId == product.Id);

            result.Add(new ProductDto
            {
                Id = product.Id,
                Sku = product.Sku,
                Name = product.Name,
                Price = product.Price,
                OnHand = stock?.OnHand ?? 0,
                Reserved = stock?.Reserved ?? 0,
                Available = stock?.Available ?? 0
            });
        }

        return result;
    }

    public async Task<ProductDto?> GetProductByIdAsync(int id)
    {
        var product = await _unitOfWork.Repository<Product>().GetByIdAsync(id);
        if (product == null) return null;

        var stock = await _unitOfWork.Repository<Stock>()
            .FirstOrDefaultAsync(s => s.ProductId == product.Id);

        return new ProductDto
        {
            Id = product.Id,
            Sku = product.Sku,
            Name = product.Name,
            Price = product.Price,
            OnHand = stock?.OnHand ?? 0,
            Reserved = stock?.Reserved ?? 0,
            Available = stock?.Available ?? 0
        };
    }

    public async Task<ProductDto> CreateProductAsync(CreateProductDto dto)
    {
        try
        {
            await _unitOfWork.BeginTransactionAsync();

            // Validar que el SKU no exista
            var existing = await _unitOfWork.Repository<Product>()
                .FirstOrDefaultAsync(p => p.Sku == dto.Sku);
            if (existing != null)
            {
                throw new InvalidOperationException("El SKU ya existe");
            }

            // Crear el producto
            var product = new Product
            {
                Sku = dto.Sku,
                Name = dto.Name,
                Price = dto.Price,
                CreatedAt = DateTime.UtcNow
            };

            await _unitOfWork.Repository<Product>().AddAsync(product);
            await _unitOfWork.SaveChangesAsync();

            // Crear el stock inicial
            var stock = new Stock
            {
                ProductId = product.Id,
                OnHand = dto.InitialStock,
                Reserved = 0
            };

            await _unitOfWork.Repository<Stock>().AddAsync(stock);
            await _unitOfWork.SaveChangesAsync();

            await _unitOfWork.CommitAsync();

            return new ProductDto
            {
                Id = product.Id,
                Sku = product.Sku,
                Name = product.Name,
                Price = product.Price,
                OnHand = stock.OnHand,
                Reserved = stock.Reserved,
                Available = stock.Available
            };
        }
        catch
        {
            await _unitOfWork.RollbackAsync();
            throw;
        }
    }

    public async Task<IEnumerable<ProductDto>> GetLowStockProductsAsync(int threshold = 10)
    {
        var products = await GetAllProductsAsync();
        return products.Where(p => p.Available <= threshold).OrderBy(p => p.Available);
    }
}
