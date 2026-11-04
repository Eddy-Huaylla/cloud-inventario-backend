namespace WebApiUpnInventario.Models;

public class Inventario
{
    public int num_inventario { get; set; }
    public string cod_producto { get; set; } = string.Empty;
    public string dsc_producto { get; set; } = string.Empty;
    public string cod_unidad { get; set; } = string.Empty;
    public string dsc_unidad { get; set; } = string.Empty;
    public string cod_area { get; set; } = string.Empty;
    public string dsc_area { get; set; } = string.Empty;
    public string dsc_ubicacion { get; set; } = string.Empty;
    public string cod_tipo_movimiento { get; set; } = string.Empty;
    public string dsc_tipo { get; set; } = string.Empty;
    public DateTime fch_movimiento { get; set; }
    public int ctd_movimiento { get; set; }
    public string cod_usuario { get; set; } = string.Empty;
    public string dsc_usuario { get; set; } = string.Empty;
}
