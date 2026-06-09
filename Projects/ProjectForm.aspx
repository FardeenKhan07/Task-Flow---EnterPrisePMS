<%@ Page Language="C#" CodeFile="ProjectForm.aspx.cs" Inherits="Projects_ProjectForm"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="litTitle" runat="server">New Project</asp:Literal> — Enterprise PM
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-folder-plus mr-2 text-primary"></i><asp:Literal ID="litHeading" runat="server">Create New Project</asp:Literal></h2>
        <div class="page-title-sub"><asp:Literal ID="litSub" runat="server">Fill in project details below</asp:Literal></div>
    </div>
    <a href="<%=ResolveUrl("~/Projects/ProjectList.aspx")%>" class="btn btn-secondary"><i class="fas fa-arrow-left"></i> Back to Projects</a>
</div>

<div class="row">
<div class="col-lg-8">
<div class="app-card">
    <div class="app-card-header"><h5><i class="fas fa-info-circle mr-2"></i>Project Information</h5></div>
    <div class="app-card-body">

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger mb-3">
            <i class="fas fa-exclamation-circle"></i><asp:Literal ID="litError" runat="server" />
        </asp:Panel>

        <asp:HiddenField ID="hfProjectID" runat="server" Value="0" />

        <div class="form-group">
            <label>Project Name <span class="text-danger">*</span></label>
            <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="e.g. Highway Bridge Construction" MaxLength="200" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ErrorMessage="Project name required." CssClass="invalid-feedback d-block" Display="Dynamic" />
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Project Code <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtCode" runat="server" CssClass="form-control" placeholder="e.g. CIVIL-003" MaxLength="50" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCode" ErrorMessage="Code required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                    <small class="text-muted">Unique identifier (auto-uppercased)</small>
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Department <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-control">
                        <asp:ListItem Value="">— Select Department —</asp:ListItem>
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlDept" InitialValue="" ErrorMessage="Department required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
        </div>

        <div class="form-group">
            <label>Description</label>
            <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" placeholder="Detailed project description, scope, objectives..." MaxLength="4000" />
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Start Date <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtStart" runat="server" CssClass="form-control" TextMode="Date" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtStart" ErrorMessage="Start date required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>End / Target Date <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtEnd" runat="server" CssClass="form-control" TextMode="Date" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEnd" ErrorMessage="End date required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-4">
                <div class="form-group">
                    <label>Priority <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Low">Low</asp:ListItem>
                        <asp:ListItem Value="Medium" Selected="True">Medium</asp:ListItem>
                        <asp:ListItem Value="High">High</asp:ListItem>
                        <asp:ListItem Value="Critical">Critical</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="col-md-4">
                <div class="form-group">
                    <label>Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Planning" Selected="True">Planning</asp:ListItem>
                        <asp:ListItem Value="Active">Active</asp:ListItem>
                        <asp:ListItem Value="OnHold">On Hold</asp:ListItem>
                        <asp:ListItem Value="Completed">Completed</asp:ListItem>
                        <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="col-md-4">
                <div class="form-group">
                    <label>Budget (₹)</label>
                    <asp:TextBox ID="txtBudget" runat="server" CssClass="form-control" placeholder="e.g. 500000" MaxLength="18" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtBudget" ValidationExpression="^\d*(\.\d{1,2})?$" ErrorMessage="Invalid amount." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
        </div>

        <asp:Panel ID="pnlCompletion" runat="server" Visible="false">
            <div class="form-group">
                <label>Completion % <span id="pctVal">0</span></label>
                <asp:TextBox ID="txtCompletion" runat="server" CssClass="form-control" TextMode="Number" Text="0" />
            </div>
        </asp:Panel>

        <div class="d-flex justify-content-end" style="gap:10px;margin-top:8px;">
            <a href="<%=ResolveUrl("~/Projects/ProjectList.aspx")%>" class="btn btn-secondary">Cancel</a>
            <asp:Button ID="btnSave" runat="server" Text="Create Project" CssClass="btn btn-primary" OnClick="btnSave_Click" />
        </div>

    </div>
</div>
</div>

<div class="col-lg-4">
    <div class="app-card">
        <div class="app-card-header"><h5><i class="fas fa-lightbulb mr-2 text-warning"></i>Tips</h5></div>
        <div class="app-card-body">
            <ul class="fs-13" style="color:var(--text-mid);line-height:2.2;padding-left:20px;">
                <li>Use a meaningful Project Code for easy reference</li>
                <li>Set realistic start and end dates</li>
                <li>Mark Critical priority for urgent projects</li>
                <li>Add detailed description for team clarity</li>
                <li>Tasks can be added after the project is created</li>
            </ul>
        </div>
    </div>
</div>
</div>

</asp:Content>
