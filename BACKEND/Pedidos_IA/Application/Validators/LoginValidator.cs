using FluentValidation;
using Pedidos_IA.Application.DTOs.Auth;

namespace Pedidos_IA.Application.Validators;

public class LoginValidator : AbstractValidator<LoginRequest>
{
    public LoginValidator()
    {
        RuleFor(x => x.Username)
            .NotEmpty()
            .WithMessage("El nombre de usuario es requerido")
            .MaximumLength(80)
            .WithMessage("El nombre de usuario no puede exceder 80 caracteres");

        RuleFor(x => x.Password)
            .NotEmpty()
            .WithMessage("La contraseña es requerida");
    }
}
