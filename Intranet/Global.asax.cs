using System;
using System.Web;

namespace Intranet
{
    public class Global : HttpApplication
    {
        private static readonly string[] PublicExtensions =
        {
            ".css", ".js", ".map", ".png", ".jpg", ".jpeg", ".gif", ".webp",
            ".ico", ".svg", ".woff", ".woff2", ".ttf", ".eot", ".html", ".htm",
            ".txt", ".xml", ".json", ".mp3"
        };

        private static readonly string[] PriceConsultantPages =
        {
            "Consultor.aspx",
            "Consultor13.aspx",
            "Consultor16.aspx",
            "ConsultorV.aspx",
            "Con16.aspx"
        };

        protected void Application_AcquireRequestState(object sender, EventArgs e)
        {
            HttpContext context = HttpContext.Current;
            if (context == null || context.Session == null)
            {
                return;
            }

            if (IsPublicRequest(context.Request))
            {
                return;
            }

            if (HasValidSession(context))
            {
                return;
            }

            CloseSessionAndRedirect(context);
        }

        private static bool IsPublicRequest(HttpRequest request)
        {
            string appRelativePath = request.AppRelativeCurrentExecutionFilePath ?? string.Empty;
            string path = request.Path ?? string.Empty;

            if (appRelativePath.Equals("~/Login.aspx", StringComparison.OrdinalIgnoreCase) ||
                path.EndsWith("/Login.aspx", StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }

            if (IsPriceConsultantRequest(path))
            {
                return true;
            }

            if (path.IndexOf(".axd", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                return true;
            }

            string extension = VirtualPathUtility.GetExtension(path) ?? string.Empty;
            for (int i = 0; i < PublicExtensions.Length; i++)
            {
                if (extension.Equals(PublicExtensions[i], StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            return false;
        }

        private static bool IsPriceConsultantRequest(string path)
        {
            if (path.IndexOf("/Vista/Sistema/", StringComparison.OrdinalIgnoreCase) < 0)
            {
                return false;
            }

            string fileName = VirtualPathUtility.GetFileName(path) ?? string.Empty;
            for (int i = 0; i < PriceConsultantPages.Length; i++)
            {
                if (fileName.Equals(PriceConsultantPages[i], StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            return false;
        }

        private static bool HasValidSession(HttpContext context)
        {
            object usuario = context.Session["USUARIO"];
            object empresa = context.Session["BD"];

            return HasValue(usuario) && HasValue(empresa);
        }

        private static bool HasValue(object value)
        {
            return value != null && !string.IsNullOrWhiteSpace(Convert.ToString(value));
        }

        private static void CloseSessionAndRedirect(HttpContext context)
        {
            context.Session.Clear();
            context.Session.Abandon();
            context.Response.Redirect("~/Login.aspx", true);
        }
    }
}
