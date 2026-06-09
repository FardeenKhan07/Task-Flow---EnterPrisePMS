<%@ Page Language="C#" CodeFile="UserForm.aspx.cs" Inherits="Admin_UserForm"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="litFormTitle" runat="server">Add User</asp:Literal> — Enterprise PM
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2>
            <i class="fas fa-user-plus mr-2 text-primary"></i>
            <asp:Literal ID="litHeading" runat="server">Add New User</asp:Literal>
        </h2>
        <div class="page-title-sub"><asp:Literal ID="litSubheading" runat="server">Create a new system user</asp:Literal></div>
    </div>
    <a href="Users.aspx" class="btn btn-secondary"><i class="fas fa-arrow-left"></i> Back to Users</a>
</div>

<div class="row justify-content-center">
<div class="col-lg-8">
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-id-card mr-2"></i>User Details</h5>
    </div>
    <div class="app-card-body">

        <asp:Panel ID="pnlError"   runat="server" Visible="false" CssClass="alert-banner alert-danger   mb-3"><i class="fas fa-exclamation-circle"></i><asp:Literal ID="litError"   runat="server"/></asp:Panel>
        <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="alert-banner alert-success  mb-3"><i class="fas fa-check-circle"></i><asp:Literal ID="litSuccess" runat="server"/></asp:Panel>

        <asp:HiddenField ID="hfUserID" runat="server" Value="0" />

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Full Name <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="e.g. John Smith" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvFN" runat="server" ControlToValidate="txtFullName" ErrorMessage="Full name required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Email Address <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="user@company.com" TextMode="Email" MaxLength="150" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Email required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Username <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="e.g. john.smith" MaxLength="50" />
                    <asp:RequiredFieldValidator ID="rfvUname" runat="server" ControlToValidate="txtUsername" ErrorMessage="Username required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                    <small class="text-muted">Lowercase, no spaces. Used to login.</small>
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Phone Number</label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="+91 99999 99999" MaxLength="20" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Role <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-control" OnSelectedIndexChanged="ddlRole_Changed" AutoPostBack="true">
                        <asp:ListItem Value="">— Select Role —</asp:ListItem>
                        <asp:ListItem Value="1">Unit Head</asp:ListItem>
                        <asp:ListItem Value="2">Manager</asp:ListItem>
                        <asp:ListItem Value="3">Employee</asp:ListItem>
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="ddlRole" InitialValue="" ErrorMessage="Role is required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-6">
                <asp:Panel ID="pnlDept" runat="server">
                    <div class="form-group">
                        <label>Department <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-control">
                            <asp:ListItem Value="">— Select Department —</asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvDept" runat="server" ControlToValidate="ddlDept" InitialValue="" ErrorMessage="Department is required." CssClass="invalid-feedback d-block" Display="Dynamic" Enabled="false" />
                    </div>
                </asp:Panel>
            </div>
        </div>

        <!-- Password fields (only for new users) -->
        <asp:Panel ID="pnlPassword" runat="server">
            <div class="row">
                <div class="col-md-6">
                    <div class="form-group">
                        <label>Password <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Min 6 characters" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvPwd" runat="server" ControlToValidate="txtPassword" ErrorMessage="Password required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revPwd" runat="server" ControlToValidate="txtPassword" ValidationExpression=".{6,}" ErrorMessage="Min 6 characters." CssClass="invalid-feedback d-block" Display="Dynamic" />
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group">
                        <label>Confirm Password <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtConfirmPwd" runat="server" CssClass="form-control" TextMode="Password" placeholder="Re-enter password" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvCPwd" runat="server" ControlToValidate="txtConfirmPwd" ErrorMessage="Confirm password required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                        <asp:CompareValidator ID="cvPwd" runat="server" ControlToValidate="txtConfirmPwd" ControlToCompare="txtPassword" ErrorMessage="Passwords do not match." CssClass="invalid-feedback d-block" Display="Dynamic" />
                    </div>
                </div>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlIsActive" runat="server" Visible="false">
            <div class="form-group">
                <div class="custom-control custom-switch">
                    <asp:CheckBox ID="chkIsActive" runat="server" CssClass="custom-control-input" ClientIDMode="Static" Checked="true" />
                    <label class="custom-control-label" for="chkIsActive">User is Active</label>
                </div>
            </div>
        </asp:Panel>

        <div class="d-flex justify-content-end" style="gap:10px;margin-top:8px;">
            <a href="Users.aspx" class="btn btn-secondary">Cancel</a>
            <asp:Button ID="btnSave" runat="server" Text="Save User" CssClass="btn btn-primary" OnClick="btnSave_Click" />
        </div>

    </div><!-- /card-body -->
</div>
</div>
</div>

</asp:Content>
