<%@ Page Title="" Language="C#" MasterPageFile="~/Vista/Main.Master" AutoEventWireup="true" CodeBehind="cumpleañeros.aspx.cs" Async="true" Inherits="Intranet.Vista.cumpleañeros" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>LCSystem 3 | Cumpleaños</title>
    <style>
        #smsProgressBar { transition: width .4s ease; min-width: 2em; }
        #progressSection { padding: 20px 10px; }
        #smsProgressText { font-size: 15px; font-weight: bold; text-align: center; margin-top: 10px; }
        #smsProgressDetail { text-align: center; color: #888; font-size: 12px; margin-top: 4px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <section class="content">
    <div class="container bootstrap snippet">
    <form method="post" runat="server">

        <div class="box box-warning box-solid notifica" runat="server" id="excepcion">
            <div class="box-header with-border">
                <h3 class="box-title">Excp Controlada</h3>
                <div class="box-tools pull-right">
                    <button type="button" class="btn btn-box-tool" data-widget="remove"><i class="fa fa-times"></i></button>
                </div>
            </div>
            <div class="box-body">
                <label id="error" runat="server"></label>
            </div>
        </div>

       

        <asp:ScriptManager runat="server" ID="ScriptManager1" EnablePageMethods="true"></asp:ScriptManager>

        <asp:UpdatePanel runat="server" id="UpdatePanel1">
            <ContentTemplate>

                <div class="box">
                    <div class="box-header with-border">
                        <h1 class="box-title"><b>Cumpleaños Clientes y Empleados SUPERMIO S.A.S</b></h1>
                    </div>
                    <div class="box-body">
                        <div class="col-md-12">
                            <div class="box">
                                <div class="box-header">

                                    <div style="margin-bottom:10px;">
                                        <button type="button" class="btn btn-primary" onclick="openSelectedModal(); return false;">
                                            <i class="fa fa-envelope-o"></i> Enviar seleccionados
                                        </button>
                                    </div>

                                    <%-- Modal de envío --%>
                                    <div id="Ingreso" runat="server" class="modal fade" role="dialog" aria-hidden="true">
                                        <div class="modal-dialog">
                                            <div class="modal-content">
                                                <div class="modal-header">
                                                    <button type="button" class="close" data-dismiss="modal" onclick="resetModal()" aria-label="Close">
                                                        <span aria-hidden="true">&times;</span>
                                                    </button>
                                                    <b class="box-title">Enviar SMS de Cumpleaños</b>
                                                </div>

                                                <div class="modal-body">

                                                    <%-- Sección del formulario --%>
                                                    <div id="formSection">
                                                        <div class="form-group">
                                                            <div class="input-group">
                                                                <span class="input-group-addon"><b>Para: </b></span>
                                                                <label id="txtnombre" runat="server" style="padding:6px 8px;"></label>
                                                            </div>
                                                        </div>
                                                        <div class="form-group">
                                                            <div class="input-group">
                                                                <span class="input-group-addon"><b>Tel: </b></span>
                                                                <label id="txttel" runat="server" style="padding:6px 8px;"></label>
                                                            </div>
                                                        </div>
                                                        <div class="form-group">
                                                            <label>Mensaje SMS:</label>
                                                            <textarea id="txtsms" class="form-control" runat="server" rows="4">En nuestro calendario siempre esta marcada la fecha de tu cumpleaños porque eres una persona muy especial para SUPERMIO. ¡Que pases un bonito dia ! ¡Muchas felicidades!. para cancelar suscripcion: https://hab.me/vvMcI9g</textarea>
                                                        </div>
                                                    </div>

                                                    <%-- Sección de progreso (oculta hasta iniciar envío masivo) --%>
                                                    <div id="progressSection" style="display:none;">
                                                        <div class="progress progress-striped active">
                                                            <div id="smsProgressBar" class="progress-bar progress-bar-info"
                                                                 role="progressbar" style="width:0%;">0%</div>
                                                        </div>
                                                        <p id="smsProgressText">Preparando envío...</p>
                                                        <p id="smsProgressDetail"></p>
                                                    </div>

                                                </div><%-- /modal-body --%>

                                                <%-- Botones normales --%>
                                                <div class="modal-footer" id="btnFooterNormal">
                                                    <asp:Button ID="cancel" runat="server" CssClass="btn btn-default" Text="Cancelar" OnClick="buttoncancel" />
                                                    <asp:Button ID="Sendsms" runat="server" CssClass="btn btn-info" Text="Enviar uno" OnClick="ButtonSend" />
                                                    <button type="button" class="btn btn-primary" onclick="iniciarEnvioSeleccionados(); return false;">
                                                        <i class="fa fa-send"></i> Enviar seleccionados
                                                    </button>
                                                </div>

                                                <%-- Botón de cierre al terminar (oculto hasta que termine el envío) --%>
                                                <div class="modal-footer" id="btnFooterClose" style="display:none;">
                                                    <button type="button" class="btn btn-success btn-block" onclick="cerrarYRefrescar()">
                                                        <i class="fa fa-check"></i> Listo — Cerrar
                                                    </button>
                                                </div>

                                            </div><%-- /modal-content --%>
                                        </div><%-- /modal-dialog --%>
                                    </div><%-- /modal --%>

                                    <%-- Botón oculto para refrescar el log vía postback parcial --%>
                                    <asp:Button ID="btnRefreshLog" runat="server" Style="display:none;" Text="" OnClick="btnRefreshLog_Click" />

                                </div><%-- /box-header --%>

                                <div class="box-body">
                                    <div class="table-responsive">
                                        <asp:HiddenField ID="hfSelected" runat="server" />
                                        <asp:GridView runat="server" id="Gridviewcumpleañeros" GridLines="None"
                                                      CssClass="table table-bordered table-hover"
                                                      AutoGenerateColumns="True">
                                            <Columns>
                                                <asp:CommandField ShowSelectButton="true" ButtonType="Image"
                                                    SelectText="Enviar SMS"
                                                    SelectImageUrl="../dist/img/iconfinder_sms_43332.png"
                                                    ControlStyle-CssClass="c"
                                                    AccessibleHeaderText="Envio SMS"
                                                    HeaderText="Envio SMS" />
                                                <asp:TemplateField HeaderText="">
                                                    <HeaderTemplate>
                                                        <input type="checkbox" id="chkAll" title="Seleccionar todos" onclick="toggleAll(this)" />
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <input type="checkbox" class="rowChk"
                                                               data-nombre='<%# Eval("Nombre") %>'
                                                               data-tel='<%# Eval("telefono") %>' />
                                                    </ItemTemplate>
                                                </asp:TemplateField>
                                            </Columns>
                                        </asp:GridView>
                                    </div>
                                </div>

                            </div><%-- /box --%>
                        </div><%-- /col-md-12 --%>

                        <div class="box">
                            <div class="box-header">
                                <h3 class="box-title">SMS enviados</h3>
                            </div>
                            <div class="box-body">
                                <div class="table-responsive">
                                    <asp:GridView id="gridviewsms_send" runat="server" GridLines="None"
                                                  CssClass="table table-striped">
                                    </asp:GridView>
                                </div>
                            </div>
                        </div>

                    </div><%-- /box-body --%>
                </div><%-- /box --%>

            </ContentTemplate>
        </asp:UpdatePanel>

        <asp:UpdateProgress id="UpdateProgress1" runat="server" AssociatedUpdatePanelID="UpdatePanel1">
            <ProgressTemplate>
                <div id="backgroud"></div>
                <div id="Progress">
                    <p style="text-align:center"><b>Procesando, espere...</b></p>
                </div>
            </ProgressTemplate>
        </asp:UpdateProgress>

    </form>
    </div>
    </section>

    <script type="text/javascript">

        // ── Selección masiva ──────────────────────────────────────────────
        function toggleAll(chk) {
            document.querySelectorAll('input.rowChk').forEach(function (c) {
                c.checked = chk.checked;
            });
        }

        // ── Abrir modal con los seleccionados ────────────────────────────
        function openSelectedModal() {
            var checks = document.querySelectorAll('input.rowChk:checked');
            var items = [], names = [];
            checks.forEach(function (chk) {
                var nombre = chk.getAttribute('data-nombre') || '';
                var tel    = chk.getAttribute('data-tel')    || '';
                if (tel) {
                    items.push(nombre + '~' + tel);
                    names.push(nombre);
                }
            });
            if (items.length === 0) {
                alert('Seleccione al menos un registro para enviar SMS.');
                return false;
            }
            var hf = document.getElementById('<%= hfSelected.ClientID %>');
            if (hf) hf.value = items.join('|');
            var lblNombre = document.getElementById('<%= txtnombre.ClientID %>');
            if (lblNombre) lblNombre.innerText = names.join(', ') + ' (' + items.length + ' personas)';
            var lblTel = document.getElementById('<%= txttel.ClientID %>');
            if (lblTel) lblTel.innerText = '';
            resetModal();
            $('#<%= Ingreso.ClientID %>').modal('show');
            return false;
        }

        // ── Restablecer el modal a su estado inicial ──────────────────────
        function resetModal() {
            document.getElementById('formSection').style.display    = 'block';
            document.getElementById('progressSection').style.display = 'none';
            document.getElementById('btnFooterNormal').style.display = 'block';
            document.getElementById('btnFooterClose').style.display  = 'none';
            var bar = document.getElementById('smsProgressBar');
            if (bar) { bar.style.width = '0%'; bar.innerText = '0%'; bar.className = 'progress-bar progress-bar-info'; }
        }

        // ── Envío masivo con progreso ─────────────────────────────────────
        var _smsQueue = [], _smsSent = 0, _smsErrors = 0;

        function iniciarEnvioSeleccionados() {
            var hf = document.getElementById('<%= hfSelected.ClientID %>');
            var smsText = document.getElementById('<%= txtsms.ClientID %>').value;
            var raw = hf ? hf.value : '';
            if (!raw) { alert('No hay destinatarios cargados.'); return; }

            _smsQueue  = raw.split('|').filter(function (x) { return x.trim(); });
            _smsSent   = 0;
            _smsErrors = 0;

            if (_smsQueue.length === 0) { alert('No hay destinatarios.'); return; }

            // Ocultar formulario, mostrar progreso
            document.getElementById('formSection').style.display    = 'none';
            document.getElementById('progressSection').style.display = 'block';
            document.getElementById('btnFooterNormal').style.display = 'none';

            _enviarSiguiente(0, smsText);
        }

        function _enviarSiguiente(index, smsText) {
            var total = _smsQueue.length;
            if (index >= total) {
                _finalizarEnvio(total);
                return;
            }
            var parts  = _smsQueue[index].split('~');
            var nombre = parts[0] || '';
            var tel    = parts[1] || '';

            _actualizarProgreso(index, total, nombre);

            PageMethods.EnviarSmsIndividual(nombre, tel, smsText,
                function (result) {
                    if (result === 'ok') _smsSent++;
                    else                 _smsErrors++;
                    _enviarSiguiente(index + 1, smsText);
                },
                function () {
                    _smsErrors++;
                    _enviarSiguiente(index + 1, smsText);
                }
            );
        }

        function _actualizarProgreso(index, total, nombre) {
            var pct = Math.round((index / total) * 100);
            var bar = document.getElementById('smsProgressBar');
            var txt = document.getElementById('smsProgressText');
            var det = document.getElementById('smsProgressDetail');
            if (bar) { bar.style.width = pct + '%'; bar.innerText = pct + '%'; }
            if (txt) txt.innerText = (index + 1) + ' de ' + total + ' — ' + pct + '% completado';
            if (det) det.innerText = 'Enviando a: ' + nombre + ' ...';
        }

        function _finalizarEnvio(total) {
            var bar = document.getElementById('smsProgressBar');
            var txt = document.getElementById('smsProgressText');
            var det = document.getElementById('smsProgressDetail');
            if (bar) {
                bar.style.width = '100%';
                bar.innerText   = '100%';
                bar.className   = _smsErrors === 0
                    ? 'progress-bar progress-bar-success'
                    : 'progress-bar progress-bar-warning';
            }
            if (txt) txt.innerText = '✓ Completado: ' + _smsSent + ' de ' + total + ' enviados'
                                     + (_smsErrors > 0 ? ' — ' + _smsErrors + ' con error' : '');
            if (det) det.innerText = '';

            // Mostrar botón "Cerrar" — el refresco del log ocurre al cerrarlo
            document.getElementById('btnFooterClose').style.display = 'block';
        }

        // Cierra el modal limpiamente y luego refresca el log (sin overlap con el backdrop)
        function cerrarYRefrescar() {
            $('#<%= Ingreso.ClientID %>').modal('hide');
            $('.modal-backdrop').remove();
            $('body').removeClass('modal-open');
            resetModal();
            setTimeout(function () {
                var btnRefresh = document.getElementById('<%= btnRefreshLog.ClientID %>');
                if (btnRefresh) btnRefresh.click();
            }, 300);
        }

    </script>

</asp:Content>
