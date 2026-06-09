<%@ Page Language="C#" CodeFile="ChangePassword.aspx.cs" Inherits="ChangePassword" AutoEventWireup="true"
    MasterPageFile="~/Includes/MasterPage.master" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Change Password — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-key mr-2 text-primary"></i>Change Password</h2>
        <div class="page-title-sub">Update your account password</div>
    </div>
</div>

<div class="row justify-content-center">
<div class="col-lg-5 col-md-7">
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-lock mr-2"></i>Set New Password</h5>
    </div>
    <div class="app-card-body">

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger mb-3">
            <i class="fas fa-exclamation-circle"></i>
            <asp:Literal ID="litError" runat="server"></asp:Literal>
        </asp:Panel>

        <asp:Panel ID="pnlFirstLogin" runat="server" Visible="false" CssClass="alert-banner alert-warning mb-3">
            <i class="fas fa-info-circle"></i>
            This is your first login. Please set a new password before continuing.
        </asp:Panel>

        <!-- Current Password (hidden on first login) -->
        <asp:Panel ID="pnlCurrentPwd" runat="server">
            <div class="form-group">
                <label>Current Password</label>
                <asp:TextBox ID="txtCurrentPwd" runat="server" CssClass="form-control"
                    TextMode="Password" placeholder="Enter current password" MaxLength="100" />
                <asp:RequiredFieldValidator ID="rfvCurrentPwd" runat="server"
                    ControlToValidate="txtCurrentPwd" ErrorMessage="Current password is required."
                    CssClass="invalid-feedback d-block" Display="Dynamic" />
            </div>
        </asp:Panel>

        <div class="form-group">
            <label>New Password</label>
            <asp:TextBox ID="txtNewPwd" runat="server" CssClass="form-control"
                TextMode="Password" placeholder="Minimum 6 characters" MaxLength="100" />
            <asp:RequiredFieldValidator ID="rfvNewPwd" runat="server"
                ControlToValidate="txtNewPwd" ErrorMessage="New password is required."
                CssClass="invalid-feedback d-block" Display="Dynamic" />
            <asp:RegularExpressionValidator ID="revNewPwd" runat="server"
                ControlToValidate="txtNewPwd"
                ValidationExpression=".{6,}"
                ErrorMessage="Password must be at least 6 characters."
                CssClass="invalid-feedback d-block" Display="Dynamic" />
        </div>

        <div class="form-group">
            <label>Confirm New Password</label>
            <asp:TextBox ID="txtConfirmPwd" runat="server" CssClass="form-control"
                TextMode="Password" placeholder="Re-enter new password" MaxLength="100" />
            <asp:RequiredFieldValidator ID="rfvConfirmPwd" runat="server"
                ControlToValidate="txtConfirmPwd" ErrorMessage="Please confirm your password."
                CssClass="invalid-feedback d-block" Display="Dynamic" />
            <asp:CompareValidator ID="cvPwd" runat="server"
                ControlToValidate="txtConfirmPwd" ControlToCompare="txtNewPwd"
                ErrorMessage="Passwords do not match."
                CssClass="invalid-feedback d-block" Display="Dynamic" />
        </div>

        <asp:Button ID="btnChange" runat="server" Text="Update Password"
            CssClass="btn btn-primary w-100"
            OnClick="btnChange_Click" />

    </div><!-- /card-body -->
</div><!-- /app-card -->
</div>
</div>

</asp:Content>
