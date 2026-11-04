using System.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using WebApiUpnInventario.Models;

namespace WebApiUpnInventario.Controllers;

[Route("api/[controller]")]
[ApiController]
public class CombosController : ControllerBase
{
    private readonly string _cadenaSql;

    public CombosController(IConfiguration config)
    {
        _cadenaSql = config.GetConnectionString("CadenaSQL") ?? string.Empty;
    }

    [HttpGet("ListarTipo")]
    public async Task<IActionResult> ListarTipo() => await EjecutarComboAsync("usp_ListarTipo");

    [HttpGet("ListarUnidad")]
    public async Task<IActionResult> ListarUnidad() => await EjecutarComboAsync("usp_ListarUnidad");

    [HttpGet("ListarArea")]
    public async Task<IActionResult> ListarArea() => await EjecutarComboAsync("usp_ListarArea");

    [HttpGet("ListarUsuario")]
    public async Task<IActionResult> ListarUsuario() => await EjecutarComboAsync("usp_ListarUsuario");

    private async Task<IActionResult> EjecutarComboAsync(string storedProcedure)
    {
        try
        {
            var lista = new List<Combos>();

            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand(storedProcedure, conexion)
            {
                CommandType = CommandType.StoredProcedure
            };

            await using var rd = await cmd.ExecuteReaderAsync();
            while (await rd.ReadAsync())
            {
                lista.Add(new Combos
                {
                    codvar = rd["codvar"]?.ToString() ?? string.Empty,
                    desvar1 = rd["desvar1"]?.ToString() ?? string.Empty
                });
            }

            return StatusCode(StatusCodes.Status200OK, new
            {
                mensaje = "OK",
                response = lista
            });
        }
        catch (Exception ex)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, new
            {
                mensaje = ex.Message,
                response = Array.Empty<Combos>()
            });
        }
    }
}
