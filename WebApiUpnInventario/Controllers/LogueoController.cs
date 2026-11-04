using System.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using WebApiUpnInventario.Models;

namespace WebApiUpnInventario.Controllers;

[Route("api/[controller]")]
[ApiController]
public class LogueoController : ControllerBase
{
    private readonly string _cadenaSql;

    public LogueoController(IConfiguration config)
    {
        _cadenaSql = config.GetConnectionString("CadenaSQL") ?? string.Empty;
    }

    [HttpGet("LogueoUsuario/{codUsuario}/{dscClave}")]
    public async Task<IActionResult> LogueoUsuario(string codUsuario, string dscClave)
    {
        try
        {
            var usuario = new Usuario();

            await using var conexion = new SqlConnection(_cadenaSql);
            await conexion.OpenAsync();

            await using var cmd = new SqlCommand("usp_LogueoUsuario", conexion)
            {
                CommandType = CommandType.StoredProcedure
            };
            cmd.Parameters.AddWithValue("@cod_usuario", codUsuario);
            cmd.Parameters.AddWithValue("@dsc_clave", dscClave);

            await using var rd = await cmd.ExecuteReaderAsync();
            if (await rd.ReadAsync())
            {
                usuario.cod_usuario = rd["cod_usuario"]?.ToString() ?? string.Empty;
                usuario.dsc_usuario = rd["dsc_usuario"]?.ToString() ?? string.Empty;
                usuario.dsc_clave = rd["dsc_clave"]?.ToString() ?? string.Empty;
            }

            return StatusCode(StatusCodes.Status200OK, new
            {
                mensaje = "OK",
                response = usuario
            });
        }
        catch (Exception ex)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, new
            {
                mensaje = ex.Message,
                response = (object?)null
            });
        }
    }
}
