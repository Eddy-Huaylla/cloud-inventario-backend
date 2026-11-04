namespace WebApiUpnInventario.Models;

public class Producto
{
    public string cod_producto { get; set; } = string.Empty;
    public string dsc_producto { get; set; } = string.Empty;
    public string cod_unidad { get; set; } = string.Empty;
    public string dsc_unidad { get; set; } = string.Empty;
    public string cod_area { get; set; } = string.Empty;
    public string dsc_area { get; set; } = string.Empty;
    public string dsc_ubicacion { get; set; } = string.Empty;
    public int ctd_stock { get; set; }
}
