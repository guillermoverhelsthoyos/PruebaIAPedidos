using AutoMapper;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Pedidos_IA.Application.DTOs.Common;
using Pedidos_IA.Application.DTOs.Customers;
using Pedidos_IA.Application.Interfaces;
using Pedidos_IA.Domain.Entities;

namespace Pedidos_IA.Controllers.V1;

[ApiController]
[Route("api/v1/customers")]
[Authorize]
[Produces("application/json")]
public class CustomersV1Controller : ControllerBase
{
    private readonly IUnitOfWork _unitOfWork;
    private readonly IMapper _mapper;
    private readonly ILogger<CustomersV1Controller> _logger;

    public CustomersV1Controller(IUnitOfWork unitOfWork, IMapper mapper, ILogger<CustomersV1Controller> logger)
    {
        _unitOfWork = unitOfWork;
        _mapper = mapper;
        _logger = logger;
    }

    /// <summary>
    /// Obtener lista de clientes
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<List<CustomerListDto>>), StatusCodes.Status200OK)]
    public async Task<ActionResult<ApiResponse<List<CustomerListDto>>>> GetCustomers([FromQuery] bool? active = null)
    {
        try
        {
            var customers = await _unitOfWork.Repository<Customer>().GetAllAsync();
            
            var filtered = customers.Where(c => !active.HasValue || c.IsActive == active.Value);
            var dtos = _mapper.Map<List<CustomerListDto>>(filtered.ToList());

            return Ok(ApiResponse<List<CustomerListDto>>.Ok(dtos));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al obtener clientes");
            return StatusCode(500, new ProblemDetails
            {
                Type = "https://httpstatuses.com/500",
                Title = "Error al obtener clientes",
                Status = StatusCodes.Status500InternalServerError,
                Detail = ex.Message,
                Instance = HttpContext.Request.Path
            });
        }
    }
}
