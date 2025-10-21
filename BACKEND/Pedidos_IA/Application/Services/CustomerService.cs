using Pedidos_IA.Application.DTOs.Customers;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Application.Services;

public class CustomerService : ICustomerService
{
    private readonly IUnitOfWork _unitOfWork;

    public CustomerService(IUnitOfWork unitOfWork)
    {
        _unitOfWork = unitOfWork;
    }

    public async Task<IEnumerable<CustomerDto>> GetAllCustomersAsync()
    {
        var customers = await _unitOfWork.Repository<Customer>().GetAllAsync();
        return customers.Select(c => new CustomerDto
        {
            Id = c.Id,
            Name = c.Name,
            TaxId = c.TaxId,
            IsActive = c.IsActive,
            CreatedAt = c.CreatedAt
        });
    }

    public async Task<CustomerDto?> GetCustomerByIdAsync(int id)
    {
        var customer = await _unitOfWork.Repository<Customer>().GetByIdAsync(id);
        if (customer == null) return null;

        return new CustomerDto
        {
            Id = customer.Id,
            Name = customer.Name,
            TaxId = customer.TaxId,
            IsActive = customer.IsActive,
            CreatedAt = customer.CreatedAt
        };
    }

    public async Task<CustomerDto> CreateCustomerAsync(CreateCustomerDto dto)
    {
        // Validar que el TaxId no exista
        var existing = await _unitOfWork.Repository<Customer>()
            .FirstOrDefaultAsync(c => c.TaxId == dto.TaxId);
        if (existing != null)
        {
            throw new InvalidOperationException("El TaxId ya existe");
        }

        var customer = new Customer
        {
            Name = dto.Name,
            TaxId = dto.TaxId,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _unitOfWork.Repository<Customer>().AddAsync(customer);
        await _unitOfWork.SaveChangesAsync();

        return new CustomerDto
        {
            Id = customer.Id,
            Name = customer.Name,
            TaxId = customer.TaxId,
            IsActive = customer.IsActive,
            CreatedAt = customer.CreatedAt
        };
    }
}
