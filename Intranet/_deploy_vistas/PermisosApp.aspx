<%@ Page Title="" Language="C#" MasterPageFile="~/Vista/Sistema/Sistema.Master" AutoEventWireup="true" CodeBehind="PermisosApp.aspx.cs" Inherits="Intranet.Vista.Sistema.PermisosApp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <form method="post" runat="server" >
    <div class="container-fluid">

        <!-- Breadcrumbs-->
        <ol class="breadcrumb">
          <li class="breadcrumb-item">
            <a href="permisosapp.aspx">Tablero Admin</a>
          </li>
          <li class="breadcrumb-item active">Principal</li>
        </ol>
        <div class="row">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <label>Sincronizacion BNET POS</label>
                    </div>
                    <div class="card-body">
                        <div class="btn-group">
                            <asp:Button Text="On" runat="server" ID="btnOn" CssClass="btn btn-success" OnClick="btnOn_Click" />
                            <asp:Button Text="Off" runat="server" ID="btnOff" CssClass="btn btn-primary" OnClick="btnOff_Click" />

                        </div>
                    </div>
                    <div class="card-footer">
                        <label></label>
                    </div>

                </div>
            </div>
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <label>CUENTAS SIN DOCUMENTOS RELACIONADOS</label>
                    </div>
                    <div class="card-body">

                        <div class="btn-group">
                            <input type="date" class="datepicker" id="txtfecha" runat="server" name="fecha" value="" />
                            <asp:Button Text="Ejecutar Procedimiento" runat="server" ID="Button2" CssClass="btn btn-primary" OnClick="btnDocRelacionados" />

                        </div>

                    </div>
                   
                    
                <div class="card-footer">
                    <label id="response" runat="server"></label>
                    <asp:Button Text="Exportar Teléfonos a Excel" runat="server" ID="btnExportTel" CssClass="btn btn-warning" OnClick="btnExportTel_Click" />
                </div>

                </div>
            </div>
            <div class="col-md-6">
                <div class="card">
    <div class="card-header">
        <label>APLICAR UTILIDAD A GRUPO DE ARTICULOS</label>
    </div>
    <div class="card-body">
  <div class="form-group row">
    <label for="Idgrupo" class="col-sm-2 col-form-label">Grupo de Articulos</label>
    <div class="col-sm-10">
        <div class="btn-group">
             <input type="text" id="txtIdGrupo" runat="server" class="form-control" name="Idgrupo" placeholder="Grupo ID" value="" />
             <asp:Button Text="Exportar articulos" runat="server" ID="Button1" CssClass="btn btn-warning" OnClick="Button1_Click" />
        </div>
    </div>
  </div>
  <div class="form-group row">
    <label for="Putil" class="col-sm-2 col-form-label">% Utilidad</label>
    <div class="col-sm-10">
     <div class="btn-group">
    
        <input type="text" id="txtPutil" runat="server" class="form-control" name="Putil" value="" placeholder="Utilidad" />
        <asp:Button Text="Aplicar" runat="server" ID="Button3" CssClass="btn btn-danger" OnClick="Button3_Click" />
    </div>
    </div>
  </div>
              
</div>
    
<div class="card-footer">
    <div class="alert alert-warning alert-dismissible" runat="server" id="alert2" visible="false">
                  <button type="button" class="close" data-dismiss="alert" aria-hidden="true">×</button>
                  <h5><i class="icon fas fa-exclamation-triangle"></i> Alert!</h5>
                 <label id="response2" runat="server"></label>
                </div>
    
    
</div>
</div>
            </div>
        </div>
        
      
        </div>
       
  </form>
</asp:Content>
