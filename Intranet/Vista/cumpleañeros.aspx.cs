using Intranet.Controlador;
using System;
using System.Diagnostics;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Intranet.Vista
{
    public partial class cumpleañeros : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
              
                excepcion.Visible = false;
                ListarCumpleñeros();
                Log_data();
            }
        }

        protected void ListarCumpleñeros()
        {
            try
            {
                var registros = Controlasql.Clistacumpleañeros();
                if (registros.Tables[0].Rows.Count > 0)
                {
                    Gridviewcumpleañeros.DataSource = registros;
                    Gridviewcumpleañeros.DataBind();
                }
                else
                {
                    Gridviewcumpleañeros.DataSource = null;
                    Gridviewcumpleañeros.DataBind();
                }
            }
            catch (Exception e)
            {
        
                excepcion.Visible = true;
                error.InnerText = "No se Muestra Inf. Error: " + e.Message;
            }
        }

        protected void Log_data()
        {
            try
            {
                string bd = Session["BD"].ToString();
                var registros = Controlasql.ClistaLog_cumples(bd);
                if (registros.Tables[0].Rows.Count > 0)
                {
                    gridviewsms_send.DataSource = registros;
                    gridviewsms_send.DataBind();
                }
                else
                {
                    gridviewsms_send.DataSource = null;
                    gridviewsms_send.DataBind();
                }
            }
            catch (Exception e)
            {
                alerta.MessageBox(this, $"{e}");
            }
        }

        // Refresca solo el log de SMS (llamado por el botón oculto desde JS al terminar envíos)
        protected void btnRefreshLog_Click(object sender, EventArgs e)
        {
            Log_data();
        }

        // WebMethod llamado desde JS para enviar un SMS individual con progreso en tiempo real
        [WebMethod(EnableSession = true)]
        public static string EnviarSmsIndividual(string nombre, string tel, string sms)
        {
            try
            {
                string bd = HttpContext.Current.Session["BD"]?.ToString() ?? "";
                string usuario = HttpContext.Current.Session["USUARIO"]?.ToString() ?? "";

                var apiUrl = $"https://api101.hablame.co/api/sms/v2.1/send/?apiKey=LyRMarMdWrdCIkxPCONFCg6Hbr6AcQ&account=10011043&token=f94dd6bde1f654cab0e08c90cd64981e&toNumber= {tel}&sms=Hola {nombre}, {sms}";

                using (var client = new HttpClient())
                {
                    Task.Run(() => client.GetAsync(apiUrl)).GetAwaiter().GetResult();
                }

                Controlasql.CClog_cumples(nombre, tel, sms, usuario, bd);
                return "ok";
            }
            catch (Exception ex)
            {
                return "error:" + ex.Message;
            }
        }

        // Envío individual desde el ícono de la fila
        protected async void ButtonSend(object sender, EventArgs e)
        {
            await SendSms(txttel.InnerText, txtnombre.InnerText, txtsms.Value);
            Log_data();
            ScriptManager.RegisterStartupScript(this, this.GetType(), "hideModal",
                "$('#" + Ingreso.ClientID + "').modal('hide'); $('.modal-backdrop').remove(); $('body').removeClass('modal-open');", true);
        }

        protected void buttoncancel(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this, this.GetType(), "hideModal",
                "$('#" + Ingreso.ClientID + "').modal('hide'); $('.modal-backdrop').remove(); $('body').removeClass('modal-open'); resetModal();", true);
        }

        protected void LinkButton1_Click(object sender, EventArgs e)
        {
            GridViewRow gr = Gridviewcumpleañeros.SelectedRow;
            string nombre = gr.Cells[3].Text;
            string telefono = gr.Cells[4].Text;
            txtnombre.InnerText = nombre;
            txttel.InnerText = telefono;
            ScriptManager.RegisterStartupScript(this, this.GetType(), "showModal",
                "$('#" + Ingreso.ClientID + "').modal('show');", true);
        }

        public async Task SendSms(string tel, string nombre, string sms)
        {
            try
            {
                var send = $"https://api101.hablame.co/api/sms/v2.1/send/?apiKey=LyRMarMdWrdCIkxPCONFCg6Hbr6AcQ&account=10011043&token=f94dd6bde1f654cab0e08c90cd64981e&toNumber= {tel}&sms=Hola {nombre}, {sms}";
                var client = new HttpClient();
                var res = await client.GetAsync(send);
                Debug.WriteLine(await res.Content.ReadAsStringAsync());
                try
                {
                    string bd = Session["BD"].ToString();
                    Controlasql.CClog_cumples(nombre, tel, sms, Session["USUARIO"].ToString(), bd);
                }
                catch (Exception ex)
                {
                    alerta.MessageBox(this, $"{ex}");
                }
                alerta.MessageBox(this, "Mensaje Enviado Exitosamente");
            }
            catch (Exception e)
            {
                alerta.MessageBox(this, $"{e}");
            }
        }
    }
}
