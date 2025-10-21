using FluentValidation;
using Pedidos_IA.Application.DTOs.Orders;

namespace Pedidos_IA.Application.Validators;

public class OrderCreateValidator : AbstractValidator<OrderCreateDto>
{
    public OrderCreateValidator()
    {
        RuleFor(x => x.CustomerId)
            .GreaterThan(0)
            .WithMessage("CustomerId debe ser mayor a 0");

        RuleFor(x => x.Lines)
            .NotEmpty()
            .WithMessage("El pedido debe tener al menos una línea")
            .Must(lines => lines != null && lines.Count > 0)
            .WithMessage("El pedido debe tener al menos una línea");

        RuleForEach(x => x.Lines)
            .SetValidator(new OrderLineCreateValidator());
    }
}

public class OrderLineCreateValidator : AbstractValidator<OrderLineCreateDto>
{
    public OrderLineCreateValidator()
    {
        RuleFor(x => x.ProductId)
            .GreaterThan(0)
            .WithMessage("ProductId debe ser mayor a 0");

        RuleFor(x => x.Qty)
            .GreaterThan(0)
            .WithMessage("La cantidad debe ser mayor a 0");

        RuleFor(x => x.UnitPrice)
            .GreaterThanOrEqualTo(0)
            .WithMessage("El precio unitario debe ser mayor o igual a 0");
    }
}

public class OrderUpdateValidator : AbstractValidator<OrderUpdateDto>
{
    public OrderUpdateValidator()
    {
        RuleFor(x => x.CustomerId)
            .GreaterThan(0)
            .WithMessage("CustomerId debe ser mayor a 0");

        RuleFor(x => x.Lines)
            .NotEmpty()
            .WithMessage("El pedido debe tener al menos una línea");

        RuleForEach(x => x.Lines)
            .SetValidator(new OrderLineCreateValidator());
    }
}
