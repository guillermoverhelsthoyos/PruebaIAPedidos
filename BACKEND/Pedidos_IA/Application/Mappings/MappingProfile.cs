using AutoMapper;
using Pedidos_IA.Application.DTOs.Customers;
using Pedidos_IA.Application.DTOs.Orders;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Application.Mappings;

public class MappingProfile : Profile
{
    public MappingProfile()
    {
        // Customer mappings
        CreateMap<Customer, CustomerListDto>();
        CreateMap<Customer, CustomerDto>();

        // Order mappings
        CreateMap<Order, OrderDto>()
            .ForMember(dest => dest.CustomerName, opt => opt.MapFrom(src => src.Customer.Name))
            .ForMember(dest => dest.Status, opt => opt.MapFrom(src => GetStatusName(src.Status)))
            .ForMember(dest => dest.StatusCode, opt => opt.MapFrom(src => (int)src.Status))
            .ForMember(dest => dest.Lines, opt => opt.MapFrom(src => src.OrderLines));

        CreateMap<OrderLine, OrderLineDto>()
            .ForMember(dest => dest.ProductSku, opt => opt.MapFrom(src => src.Product.Sku))
            .ForMember(dest => dest.ProductName, opt => opt.MapFrom(src => src.Product.Name));

        CreateMap<OrderCreateDto, Order>()
            .ForMember(dest => dest.OrderLines, opt => opt.Ignore());

        CreateMap<OrderLineCreateDto, OrderLine>();
    }

    private string GetStatusName(OrderStatus status)
    {
        return status switch
        {
            OrderStatus.New => "Nuevo",
            OrderStatus.Confirmed => "Confirmado",
            OrderStatus.Canceled => "Anulado",
            _ => "Desconocido"
        };
    }
}
