<%@ Page Language="C#" CodeFile="Users.aspx.cs" Inherits="Admin_Users"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">User Management — Enterprise PM</asp:Content>
<asp:Content ID="cHead"  ContentPlaceHolderID="HeadContent"  runat="server">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap4.min.css" />
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-users mr-2 text-primary"></i>User Management</h2>
        <div class="page-title-sub">Create and manage system users across all departments</div>
    </div>
    <a href="<%=ResolveUrl("~/Admin/UserForm.aspx")%>" class="btn btn-primary">
        <i class="fas fa-user-plus"></i> Add New User
    </a>
</div>

<!-- Filter Bar -->
<div class="app-card mb-3">
    <div class="app-card-body py-3">
        <div class="row align-items-end">
            <div class="col-md-3 mb-2 mb-md-0">
                <label class="form-group mb-1" style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Filter by Role</label>
                <asp:DropDownList ID="ddlRoleFilter" runat="server" CssClass="form-control" OnSelectedIndexChanged="ddlRoleFilter_Changed" AutoPostBack="true">
                    <asp:ListItem Value="">All Roles</asp:ListItem>
                    <asp:ListItem Value="1">Unit Head</asp:ListItem>
                    <asp:ListItem Value="2">Manager</asp:ListItem>
                    <asp:ListItem Value="3">Employee</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3 mb-2 mb-md-0">
                <label class="form-group mb-1" style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Filter by Department</label>
                <asp:DropDownList ID="ddlDeptFilter" runat="server" CssClass="form-control" OnSelectedIndexChanged="ddlDeptFilter_Changed" AutoPostBack="true">
                    <asp:ListItem Value="0">All Departments</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3 mb-2 mb-md-0">
                <label class="form-group mb-1" style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Status</label>
                <asp:DropDownList ID="ddlStatusFilter" runat="server" CssClass="form-control" OnSelectedIndexChanged="ddlStatusFilter_Changed" AutoPostBack="true">
                    <asp:ListItem Value="">All</asp:ListItem>
                    <asp:ListItem Value="1">Active</asp:ListItem>
                    <asp:ListItem Value="0">Inactive</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3">
                <asp:Button ID="btnReset" runat="server" Text="Reset Filters" CssClass="btn btn-secondary w-100" OnClick="btnReset_Click" />
            </div>
        </div>
    </div>
</div>

<!-- Users Table -->
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-list mr-2"></i>All Users (<asp:Literal ID="litCount" runat="server">0</asp:Literal>)</h5>
    </div>
    <div class="app-card-body p-0">
        <div class="table-responsive">
            <table class="app-table" id="usersTable">
                <thead>
                    <tr>
                        <th style="width:40px;">#</th>
                        <th style="min-width:200px;">User</th>
                        <th style="min-width:120px;">Username</th>
                        <th style="width:110px;">Role</th>
                        <th style="min-width:130px;">Department</th>
                        <th style="width:120px;">Phone</th>
                        <th style="width:90px;">Status</th>
                        <th style="min-width:140px;">Last Login</th>
                        <th style="width:90px;" class="text-center">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="text-muted fs-12"><%#Container.ItemIndex + 1%></td>
                                <td>
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="user-avatar" <%# "style='width:32px;height:32px;font-size:11px;flex-shrink:0;background:" + GetAvatarColor(Eval("RoleName").ToString()) + ";'" %>>
                                            <%#GetInitials(Eval("FullName").ToString())%>
                                        </div>
                                        <div>
                                            <div class="fw-600"><%#Eval("FullName")%></div>
                                            <div class="fs-12 text-muted"><%#Eval("Email")%></div>
                                        </div>
                                    </div>
                                </td>
                                <td><code style="font-size:12px;"><%#Eval("Username")%></code></td>
                                <td>
                                    <span class="badge-status <%#GetRoleBadge(Eval("RoleName").ToString())%>">
                                        <%#Eval("RoleName")%>
                                    </span>
                                </td>
                                <td><%#Eval("DeptName") != DBNull.Value ? Eval("DeptName").ToString() : "<span class='text-muted'>—</span>"%></td>
                                <td class="text-muted fs-12"><%#Eval("Phone") != DBNull.Value ? Eval("Phone").ToString() : "—"%></td>
                                <td>
                                    <asp:Panel runat="server" Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>'>
                                        <span class="badge-status status-active"><i class="fas fa-circle" style="font-size:8px;"></i> Active</span>
                                    </asp:Panel>
                                    <asp:Panel runat="server" Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>'>
                                        <span class="badge-status status-cancelled">Inactive</span>
                                    </asp:Panel>
                                </td>
                                <td class="fs-12 text-muted">
                                    <%#Eval("LastLoginAt") != DBNull.Value ? Convert.ToDateTime(Eval("LastLoginAt")).ToString("dd MMM yyyy HH:mm") : "Never"%>
                                </td>
                                <td>
                                    <div class="d-flex" style="gap:6px;">
                                        <a href='<%=ResolveUrl("~/Admin/UserForm.aspx")%>?id=<%#Eval("UserID")%>' class="btn btn-sm btn-secondary" title="Edit">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <asp:LinkButton ID="btnToggle" runat="server" CssClass="btn btn-sm btn-warning"
                                            CommandName="Toggle" CommandArgument='<%#Eval("UserID").ToString() + "|" + Eval("IsActive").ToString()%>'
                                            OnClientClick="return confirm('Toggle user active status?');"
                                            title="Toggle Status">
                                            <i class="fas fa-power-off"></i>
                                        </asp:LinkButton>
                                    </div>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
$(document).ready(function () {
    $('#usersTable').DataTable({
        pageLength: 15,
        order: [[1, 'asc']],
        columnDefs: [{ orderable: false, targets: [0, 8] }],
        language: { search: '<i class="fas fa-search"></i>', searchPlaceholder: 'Search users...' }
    });
});
</script>
</asp:Content>
