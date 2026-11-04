using System.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using WebApiUpnInventario.Models;

namespace WebApiUpnInventario.Controllers;

[Route("api/[controller]")]
[ApiController]
public class InventarioController : ControllerBase
{
    private readonly string _cadenaSql;

    public InventarioController(IConfiguration config)
    {
        _cadenaSql = config.GetConnectionString("CadenaSQL") ?? string.Empty;
    }

    [HttpPut("InsertarInventario")]
    public async Task<IActionResult> InsertarInventario([FromBody] Inventario objeto)
    {
        try
        {
            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand("usp_InsertarInventario", conexion)
            {
                CommandType = CommandType.StoredProcedure
            };

            cmd.Parameters.AddWithValue("@cod_producto", objeto.cod_producto);
            cmd.Parameters.AddWithValue("@cod_tipo_movimiento", objeto.cod_tipo_movimiento);
            cmd.Parameters.AddWithValue("@ctd_movimiento", objeto.ctd_movimiento);
            cmd.Parameters.AddWithValue("@cod_usuario", objeto.cod_usuario);

            await cmd.ExecuteNonQueryAsync();

            return StatusCode(StatusCodes.Status200OK, new
            {
                mensaje = "OK"
            });
        }
        catch (Exception ex)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, new
            {
                mensaje = ex.Message
            });
        }
    }

    [HttpGet("ListarInventario")]
    public async Task<IActionResult> ListarInventario()
    {
        return await ConsultarMovimientosAsync("usp_ListarInventario");
    }

    [HttpGet("ListarInventarioxProducto/{codProducto}")]
    public async Task<IActionResult> ListarInventarioxProducto(string codProducto)
    {
        return await ConsultarMovimientosAsync(
            "usp_ListarInventarioxProducto",
            new SqlParameter("@cod_producto", codProducto)
        );
    }

    [HttpGet("ListarInventarioxUsuario/{codUsuario}")]
    public async Task<IActionResult> ListarInventarioxUsuario(string codUsuario)
    {
        return await ConsultarMovimientosAsync(
            "usp_ListarInventarioxUsuario",
            new SqlParameter("@cod_usuario", codUsuario)
        );
    }

    private async Task<IActionResult> ConsultarMovimientosAsync(
        string storedProcedure,
        SqlParameter? parametro = null)
    {
        try
        {
            var lista = new List<Inventario>();

            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand(storedProcedure, conexion)
            {
                CommandType = CommandType.StoredProcedure
            };

            if (parametro != null)
            {
                cmd.Parameters.Add(parametro);
            }

            await using var rd = await cmd.ExecuteReaderAsync();
            while (await rd.ReadAsync())
            {
                lista.Add(new Inventario
                {
                    num_inventario = Convert.ToInt32(rd["num_inventario"]),
                    cod_producto = rd["cod_producto"]?.ToString() ?? string.Empty,
                    dsc_producto = rd["dsc_producto"]?.ToString() ?? string.Empty,
                    cod_unidad = rd["cod_unidad"]?.ToString() ?? string.Empty,
                    dsc_unidad = rd["dsc_unidad"]?.ToString() ?? string.Empty,
                    cod_area = rd["cod_area"]?.ToString() ?? string.Empty,
                    dsc_area = rd["dsc_area"]?.ToString() ?? string.Empty,
                    dsc_ubicacion = rd["dsc_ubicacion"]?.ToString() ?? string.Empty,
                    cod_tipo_movimiento = rd["cod_tipo_movimiento"]?.ToString() ?? string.Empty,
                    dsc_tipo = rd["dsc_tipo"]?.ToString() ?? string.Empty,
                    fch_movimiento = Convert.ToDateTime(rd["fch_movimiento"]),
                    ctd_movimiento = Convert.ToInt32(rd["ctd_movimiento"]),
                    cod_usuario = rd["cod_usuario"]?.ToString() ?? string.Empty,
                    dsc_usuario = rd["dsc_usuario"]?.ToString() ?? string.Empty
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
                response = Array.Empty<Inventario>()
            });
        }
    }
}
