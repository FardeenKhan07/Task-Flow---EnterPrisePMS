<%@ Page Language="C#" CodeFile="EmailSettings.aspx.cs" Inherits="Admin_EmailSettings"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Email Settings — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-envelope-open-text mr-2 text-primary"></i>Email Settings</h2>
        <div class="page-title-sub">Configure SMTP server for automated email notifications</div>
    </div>
</div>

<div class="row">
<div class="col-lg-7">
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-server mr-2"></i>SMTP Configuration</h5>
        <span class="badge-status" id="smtpStatusBadge" runat="server">Not Configured</span>
    </div>
    <div class="app-card-body">

        <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="alert-banner alert-success mb-3">
            <i class="fas fa-check-circle"></i><asp:Literal ID="litSuccess" runat="server" />
        </asp:Panel>
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger mb-3">
            <i class="fas fa-exclamation-circle"></i><asp:Literal ID="litError" runat="server" />
        </asp:Panel>

        <div class="row">
            <div class="col-md-8">
                <div class="form-group">
                    <label>SMTP Server <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtSMTPServer" runat="server" CssClass="form-control" placeholder="e.g. smtp.gmail.com" MaxLength="200" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSMTPServer" ErrorMessage="SMTP server required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-4">
                <div class="form-group">
                    <label>Port <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtPort" runat="server" CssClass="form-control" placeholder="587" MaxLength="5" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPort" ErrorMessage="Port required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Sender Email <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtSenderEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="noreply@company.com" MaxLength="150" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSenderEmail" ErrorMessage="Sender email required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Sender Display Name</label>
                    <asp:TextBox ID="txtSenderName" runat="server" CssClass="form-control" placeholder="Enterprise PM System" MaxLength="100" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>SMTP Username</label>
                    <asp:TextBox ID="txtSMTPUser" runat="server" CssClass="form-control" placeholder="your@gmail.com" MaxLength="150" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>SMTP Password / App Password</label>
                    <asp:TextBox ID="txtSMTPPass" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter app password" MaxLength="300" />
                    <small class="text-muted">For Gmail: use an <a href="https://myaccount.google.com/apppasswords" target="_blank">App Password</a>.</small>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <div class="custom-control custom-switch">
                        <asp:CheckBox ID="chkSSL" runat="server" CssClass="custom-control-input" ClientIDMode="Static" Checked="true" />
                        <label class="custom-control-label" for="chkSSL">Enable SSL/TLS</label>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <div class="custom-control custom-switch">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="custom-control-input" ClientIDMode="Static" />
                        <label class="custom-control-label" for="chkActive">Enable Email Notifications</label>
                    </div>
                </div>
            </div>
        </div>

        <div class="d-flex" style="gap:10px;">
            <asp:Button ID="btnSave" runat="server" Text="Save Settings" CssClass="btn btn-primary" OnClick="btnSave_Click" />
            <asp:Button ID="btnTest" runat="server" Text="Send Test Email" CssClass="btn btn-secondary" OnClick="btnTest_Click" CausesValidation="false" />
        </div>

    </div>
</div>
</div>

<div class="col-lg-5">
    <div class="app-card">
        <div class="app-card-header"><h5><i class="fas fa-info-circle mr-2 text-info"></i>Configuration Guide</h5></div>
        <div class="app-card-body">
            <p class="fs-13 text-muted">Automated emails are sent for:</p>
            <ul class="fs-13" style="color:var(--text-mid);line-height:2;">
                <li><i class="fas fa-check text-success mr-2"></i>New task assignments</li>
                <li><i class="fas fa-check text-success mr-2"></i>Due date reminders (1 day before)</li>
                <li><i class="fas fa-check text-success mr-2"></i>Overdue task alerts</li>
                <li><i class="fas fa-check text-success mr-2"></i>Project status changes</li>
                <li><i class="fas fa-check text-success mr-2"></i>New user welcome email</li>
            </ul>
            <div class="alert-banner alert-warning mt-3" style="font-size:12px;">
                <i class="fas fa-exclamation-triangle"></i>
                Gmail requires 2-Step Verification to be ON and an App Password generated from your Google Account.
            </div>
        </div>
    </div>
</div>
</div>

</asp:Content>
