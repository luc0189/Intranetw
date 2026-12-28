using Intranet.Controlador;
using Intranet.modelo;
using SpreadsheetLight;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Intranet.Vista.Sistema
{
    public partial class PermisosApp : System.Web.UI.Page
    {
       
        protected void Page_Load(object sender, EventArgs e )
        {
            
            if (!Page.IsPostBack)
            {
               
                alert2.Visible = false;
                consultausuariosincro();
            }
        }
        public void consultausuariosincro()
        {
            try
            {

                var registros = ControlaSql.Cverificausuariosincro();
                if (registros.Tables[0].Rows.Count > 0)
                {
                    btnOn.Enabled = false;
                    btnOff.Enabled = true;
                }


            }
            catch (Exception ex)
            {
                btnOn.Enabled = true;
                btnOff.Enabled = false;
            }
        }

        protected void btnOn_Click(object sender, EventArgs e)
        {
            try
            {

                var registros = ControlaSql.Cactivasincro();
                if (registros >= -1)
                {
                    btnOn.Enabled = false;
                    btnOff.Enabled = true;
                }
                else
                {
                    btnOn.Enabled = true;
                    btnOff.Enabled = false;
                }
            }
            catch (Exception ex)
            {

            }
        }

        protected void btnOff_Click(object sender, EventArgs e)
        {
            try
            {

                var registros = ControlaSql.Cinactivasincro();
                if (registros >= -1)
                {
                    btnOn.Enabled = true;
                    btnOff.Enabled = false;
                }
                else
                {
                    btnOn.Enabled = false;
                    btnOff.Enabled = true;
                }
            }
            catch (Exception ex)
            {
            }
        }

    


        protected  void btnDocRelacionados(object sender, EventArgs e)
        {
            ControlaSql cInstance = new ControlaSql();
            try
            {

                string registros = cInstance.GetRespuestaDocRelacionados(txtfecha.Value.ToString());
                response.InnerText=registros;
            }
            catch (Exception ex)
            {
                response.InnerText=ex.Message;
            }
        }

        protected void btnExportTel_Click(object sender, EventArgs e)
        {
            try
            {
                // 1. Consulta SQL usando la estructura de Modelos.cs
                Modelos modelos = new Modelos();
                // Reemplaza la línea problemática por:
                DataSet ds = modelos.EjecutarConsultaTelefonos();

                // 2. Exporta a Excel usando SpreadsheetLight
                SLDocument sl = new SLDocument();
                sl.AddWorksheet("Telefonos");

                if (ds.Tables.Count > 0)
                {
                    sl.ImportDataTable(1, 1, ds.Tables[0], true);
                }

                string guid = Guid.NewGuid().ToString();
                string fileName = $"Telefonos_{guid}.xlsx";
                string path = Server.MapPath("~/text/" + fileName);
                sl.SaveAs(path);

                // 3. Descarga el archivo
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                Response.AppendHeader("Content-Disposition", $"attachment;filename={fileName}");
                Response.TransmitFile(path);
                Response.End();
            }
            catch (Exception ex)
            {
                response.InnerText = "Error al exportar: " + ex.Message;
            }
        }

        protected void Button3_Click(object sender, EventArgs e)
        {
            alert2.Visible = false;
            if (!string.IsNullOrWhiteSpace(txtIdGrupo.Value)&& !string.IsNullOrWhiteSpace(txtPutil.Value))
            {
                ControlaSql cInstance = new ControlaSql();
                try
                {
                    int put = Convert.ToInt32(txtPutil.Value);
                    string registros = cInstance.GetRespuestaAplicarcambioutilidad(txtIdGrupo.Value.ToString(), put);
                    response2.InnerText = registros;
                    alert2.Visible = true;
                }
                catch (Exception ex)
                {
                    response2.InnerText = ex.Message;
                }
            }
            else
            {
                alert2.Visible = true;
                response2.InnerText = " Debe registrar un valor en los campos Grupo y Utilidad";
            }
           
        }

        protected void Button1_Click(object sender, EventArgs e)
        {
            alert2.Visible = false;
            if (!string.IsNullOrWhiteSpace(txtIdGrupo.Value))
            {
                try
                {
                    // 1. Consulta SQL usando la estructura de Modelos.cs
                    Modelos modelos = new Modelos();
                    // Reemplaza la línea problemática por:
                    DataSet ds = modelos.GetArticulosGroupID(txtIdGrupo.Value.ToString());

                    // 2. Exporta a Excel usando SpreadsheetLight
                    SLDocument sl = new SLDocument();
                    sl.AddWorksheet("Articulos");

                    if (ds.Tables.Count > 0)
                    {
                        sl.ImportDataTable(1, 1, ds.Tables[0], true);
                    }

                    string guid = Guid.NewGuid().ToString();
                    string fileName = $"Articulos_{guid}.xlsx";
                    string path = Server.MapPath("~/text/" + fileName);
                    sl.SaveAs(path);

                    // 3. Descarga el archivo
                    Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Response.AppendHeader("Content-Disposition", $"attachment;filename={fileName}");
                    Response.TransmitFile(path);
                    Response.End();
                    alert2.Visible = false;
                }
                catch (Exception ex)
                {
                   
                    response.InnerText = "Error al exportar: " + ex.Message;
                }
            }
            else
            {
                alert2.Visible = true;
                response2.InnerText = " Debe registrar un ID de Grupo";
            }
           
            
        }
    }
}