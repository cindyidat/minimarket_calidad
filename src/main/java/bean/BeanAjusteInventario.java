package bean;

public class BeanAjusteInventario {

    private int    idAjuste;
    private int    idLote;
    private int    idProducto;
    private String nombreProducto;   // se llena con JOIN al listar
    private String fechaVencimientoLote; // se llena con JOIN al listar
    private int    stockSistema;
    private int    stockFisico;
    private int    diferencia;       // stockFisico - stockSistema
    private String motivo;
    private String supervisorAut;
    private String usuarioRegistra;
    private String fechaAjuste;

    public BeanAjusteInventario() {}

    public int    getIdAjuste()                       { return idAjuste; }
    public void   setIdAjuste(int v)                  { this.idAjuste = v; }
    public int    getIdLote()                         { return idLote; }
    public void   setIdLote(int v)                    { this.idLote = v; }
    public int    getIdProducto()                     { return idProducto; }
    public void   setIdProducto(int v)                { this.idProducto = v; }
    public String getNombreProducto()                 { return nombreProducto; }
    public void   setNombreProducto(String v)         { this.nombreProducto = v; }
    public String getFechaVencimientoLote()           { return fechaVencimientoLote; }
    public void   setFechaVencimientoLote(String v)   { this.fechaVencimientoLote = v; }
    public int    getStockSistema()                   { return stockSistema; }
    public void   setStockSistema(int v)              { this.stockSistema = v; }
    public int    getStockFisico()                    { return stockFisico; }
    public void   setStockFisico(int v)               { this.stockFisico = v; }
    public int    getDiferencia()                     { return diferencia; }
    public void   setDiferencia(int v)                { this.diferencia = v; }
    public String getMotivo()                         { return motivo; }
    public void   setMotivo(String v)                 { this.motivo = v; }
    public String getSupervisorAut()                  { return supervisorAut; }
    public void   setSupervisorAut(String v)          { this.supervisorAut = v; }
    public String getUsuarioRegistra()                { return usuarioRegistra; }
    public void   setUsuarioRegistra(String v)        { this.usuarioRegistra = v; }
    public String getFechaAjuste()                    { return fechaAjuste; }
    public void   setFechaAjuste(String v)            { this.fechaAjuste = v; }
}