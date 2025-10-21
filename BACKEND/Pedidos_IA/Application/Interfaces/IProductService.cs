using Pedidos_IA.Application.DTOs.Products;

namespace Pedidos_IA.Application.Interfaces;

public interface IProductService
{
    Task<IEnumerable<ProductDto>> GetAllProductsAsync();
    Task<ProductDto?> GetProductByIdAsync(int id);
    Task<ProductDto> CreateProductAsync(CreateProductDto dto);
    Task<IEnumerable<ProductDto>> GetLowStockProductsAsync(int threshold = 10);
}
