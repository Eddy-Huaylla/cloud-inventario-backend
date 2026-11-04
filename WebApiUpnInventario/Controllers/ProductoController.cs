using System.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using WebApiUpnInventario.Models;

namespace WebApiUpnInventario.Controllers;

[Route("api/[controller]")]
[ApiController]
public class ProductoController : ControllerBase
{
    private readonly string _cadenaSql;

    public ProductoController(IConfiguration config)
    {
        _cadenaSql = config.GetConnectionString("CadenaSQL") ?? string.Empty;
    }

    [HttpGet("ListarProducto")]
    public async Task<IActionResult> ListarProducto()
    {
        try
        {
            var lista = new List<Producto>();

            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand("usp_ListarProducto", conexion)
            {
                CommandType = CommandType.StoredProcedure
            };

            await using var rd = await cmd.ExecuteReaderAsync();
            while (await rd.ReadAsync())
            {
                lista.Add(new Producto
                {
                    cod_producto = rd["cod_producto"]?.ToString() ?? string.Empty,
                    dsc_producto = rd["dsc_producto"]?.ToString() ?? string.Empty,
                    cod_unidad = rd["cod_unidad"]?.ToString() ?? string.Empty,
                    dsc_unidad = rd["dsc_unidad"]?.ToString() ?? string.Empty,
                    cod_area = rd["cod_area"]?.ToString() ?? string.Empty,
                    dsc_area = rd["dsc_area"]?.ToString() ?? string.Empty,
                    dsc_ubicacion = rd["dsc_ubicacion"]?.ToString() ?? string.Empty,
                    ctd_stock = Convert.ToInt32(rd["ctd_stock"])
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
                response = Array.Empty<Producto>()
            });
        }
    }

    [HttpPut("InsertarProducto")]
    public async Task<IActionResult> InsertarProducto([FromBody] Producto objeto)
    {
        try
        {
            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand("usp_InsertarProducto", conexion)
            {
                CommandType = CommandType.StoredProcedure
            };

            cmd.Parameters.AddWithValue("@dsc_producto", objeto.dsc_producto);
            cmd.Parameters.AddWithValue("@cod_unidad", objeto.cod_unidad);
            cmd.Parameters.AddWithValue("@cod_area", objeto.cod_area);
            cmd.Parameters.AddWithValue("@ctd_stock", objeto.ctd_stock);

            var outParam = new SqlParameter("@cod_producto_out", SqlDbType.VarChar, 15)
            {
                Direction = ParameterDirection.Output
            };
            cmd.Parameters.Add(outParam);

            await cmd.ExecuteNonQueryAsync();

            var codigoGenerado = outParam.Value?.ToString() ?? string.Empty;

            return StatusCode(StatusCodes.Status200OK, new
            {
                mensaje = "OK",
                cod_producto = codigoGenerado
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
}
