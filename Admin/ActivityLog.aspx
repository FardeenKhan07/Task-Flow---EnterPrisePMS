<%@ Page Language="C#" CodeFile="ActivityLog.aspx.cs" Inherits="Admin_ActivityLog"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Activity Log — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-history mr-2 text-primary"></i>Activity Log</h2>
        <div class="page-title-sub">Complete audit trail of all system actions</div>
    </div>
    <asp:Button ID="btnExport" runat="server" Text="Export CSV" CssClass="btn btn-secondary" OnClick="btnExport_Click" CausesValidation="false" />
</div>

<!-- Filters -->
<div class="app-card mb-3">
    <div class="app-card-body py-3">
        <div class="row align-items-end">
            <div class="col-md-3 mb-2 mb-md-0">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Action Type</label>
                <asp:DropDownList ID="ddlAction" runat="server" CssClass="form-control" OnSelectedIndexChanged="ApplyFilters" AutoPostBack="true">
                    <asp:ListItem Value="">All Actions</asp:ListItem>
                    <asp:ListItem Value="Create">Create</asp:ListItem>
                    <asp:ListItem Value="Update">Update</asp:ListItem>
                    <asp:ListItem Value="Delete">Delete</asp:ListItem>
                    <asp:ListItem Value="Login">Login</asp:ListItem>
                    <asp:ListItem Value="Logout">Logout</asp:ListItem>
                    <asp:ListItem Value="StatusChange">Status Change</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3 mb-2 mb-md-0">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Entity Type</label>
                <asp:DropDownList ID="ddlEntity" runat="server" CssClass="form-control" OnSelectedIndexChanged="ApplyFilters" AutoPostBack="true">
                    <asp:ListItem Value="">All Entities</asp:ListItem>
                    <asp:ListItem Value="Project">Project</asp:ListItem>
                    <asp:ListItem Value="Task">Task</asp:ListItem>
                    <asp:ListItem Value="User">User</asp:ListItem>
                    <asp:ListItem Value="Department">Department</asp:ListItem>
                    <asp:ListItem Value="System">System</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-2 mb-2 mb-md-0">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">From Date</label>
                <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" />
            </div>
            <div class="col-md-2 mb-2 mb-md-0">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">To Date</label>
                <asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" />
            </div>
            <div class="col-md-2">
                <asp:Button ID="btnFilter" runat="server" Text="Filter" CssClass="btn btn-primary w-100" OnClick="ApplyFilters" />
            </div>
        </div>
    </div>
</div>

<!-- Log Table -->
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-list mr-2"></i>Log Entries (<asp:Literal ID="litCount" runat="server">0</asp:Literal>)</h5>
    </div>
    <div class="app-card-body p-0">
        <div class="table-responsive">
            <table class="app-table" id="logTable">
                <thead>
                    <tr>
                        <th style="width:130px;white-space:nowrap;">Time</th>
                        <th style="min-width:150px;">User</th>
                        <th style="min-width:120px;">Department</th>
                        <th style="width:110px;">Action</th>
                        <th style="width:110px;">Entity</th>
                        <th style="min-width:200px;">Description</th>
                        <th style="width:120px;">IP Address</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptLog" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fs-12 text-muted" style="white-space:nowrap;">
                                    <%#Convert.ToDateTime(Eval("LoggedAt")).ToString("dd MMM yy HH:mm")%>
                                </td>
                                <td>
                                    <div class="fw-600 fs-13"><%#Eval("FullName") != DBNull.Value ? Eval("FullName") : "System"%></div>
                                    <div class="fs-12 text-muted"><%#Eval("Username") != DBNull.Value ? Eval("Username").ToString() : ""%></div>
                                </td>
                                <td class="fs-12 text-muted"><%#Eval("DeptName") != DBNull.Value ? Eval("DeptName").ToString() : "—"%></td>
                                <td>
                                    <span class="badge-status <%#GetActionBadge(Eval("ActionType").ToString())%>">
                                        <%#Eval("ActionType")%>
                                    </span>
                                </td>
                                <td class="fs-12">
                                    <span style="font-weight:600;"><%#Eval("EntityType") != DBNull.Value ? Eval("EntityType").ToString() : ""%></span>
                                    <%#Eval("EntityID") != DBNull.Value ? " #" + Eval("EntityID") : ""%>
                                </td>
                                <td class="fs-13" style="max-width:300px;word-break:break-word;"><%#Eval("Description")%></td>
                                <td class="fs-12 text-muted"><%#Eval("IPAddress")%></td>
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
    $('#logTable').DataTable({ pageLength: 25, order: [[0, 'desc']], columnDefs: [{ orderable: false, targets: [5] }] });
});
</script>
</asp:Content>
