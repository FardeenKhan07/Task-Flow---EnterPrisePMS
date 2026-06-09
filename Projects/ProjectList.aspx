<%@ Page Language="C#" CodeFile="ProjectList.aspx.cs" Inherits="Projects_ProjectList"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Projects — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- Page Header -->
<div class="page-header">
    <div>
        <h2><i class="fas fa-folder-open mr-2" style="color:var(--primary);"></i>All Projects</h2>
        <div class="page-title-sub">
            <asp:Literal ID="litSubtitle" runat="server">Manage and track all department projects</asp:Literal>
        </div>
    </div>
    <asp:Panel ID="pnlAddBtn" runat="server">
        <a href="<%=ResolveUrl("~/Projects/ProjectForm.aspx")%>" class="btn btn-primary">
            <i class="fas fa-plus"></i> New Project
        </a>
    </asp:Panel>
</div>

<!-- Quick Stats -->
<div class="row mb-4">
    <div class="col-6 col-md-3 mb-3">
        <div class="stat-card stat-primary fade-in-up">
            <div class="stat-icon"><i class="fas fa-folder"></i></div>
            <div class="stat-value"><asp:Literal ID="litTotal" runat="server">0</asp:Literal></div>
            <div class="stat-label">Total Projects</div>
        </div>
    </div>
    <div class="col-6 col-md-3 mb-3">
        <div class="stat-card stat-success fade-in-up">
            <div class="stat-icon"><i class="fas fa-play-circle"></i></div>
            <div class="stat-value"><asp:Literal ID="litActive" runat="server">0</asp:Literal></div>
            <div class="stat-label">Active</div>
        </div>
    </div>
    <div class="col-6 col-md-3 mb-3">
        <div class="stat-card stat-warning fade-in-up">
            <div class="stat-icon"><i class="fas fa-pause-circle"></i></div>
            <div class="stat-value"><asp:Literal ID="litOnHold" runat="server">0</asp:Literal></div>
            <div class="stat-label">On Hold</div>
        </div>
    </div>
    <div class="col-6 col-md-3 mb-3">
        <div class="stat-card stat-danger fade-in-up">
            <div class="stat-icon"><i class="fas fa-exclamation-triangle"></i></div>
            <div class="stat-value"><asp:Literal ID="litOverdue" runat="server">0</asp:Literal></div>
            <div class="stat-label">Overdue</div>
        </div>
    </div>
</div>

<!-- Filter Bar -->
<div class="app-card mb-4">
    <div class="app-card-body" style="padding:16px 22px;">
        <div class="row align-items-end">
            <div class="col-lg-3 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">Department</label>
                <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-control"
                    OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="0">All Departments</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-lg-2 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control"
                    OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="">All Status</asp:ListItem>
                    <asp:ListItem Value="Planning">Planning</asp:ListItem>
                    <asp:ListItem Value="Active">Active</asp:ListItem>
                    <asp:ListItem Value="OnHold">On Hold</asp:ListItem>
                    <asp:ListItem Value="Completed">Completed</asp:ListItem>
                    <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-lg-2 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">Priority</label>
                <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-control"
                    OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="">All Priorities</asp:ListItem>
                    <asp:ListItem Value="Critical">Critical</asp:ListItem>
                    <asp:ListItem Value="High">High</asp:ListItem>
                    <asp:ListItem Value="Medium">Medium</asp:ListItem>
                    <asp:ListItem Value="Low">Low</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-lg-2 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">View</label>
                <div class="btn-group view-toggle w-100">
                    <button type="button" id="btnTableView" class="btn btn-secondary active"
                            onclick="setView('table')">
                        <i class="fas fa-table"></i> Table
                    </button>
                    <button type="button" id="btnCardView" class="btn btn-secondary"
                            onclick="setView('card')">
                        <i class="fas fa-th-large"></i> Cards
                    </button>
                </div>
            </div>
            <div class="col-lg-3 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:transparent;">Reset</label>
                <asp:Button ID="btnReset" runat="server" Text="Reset Filters"
                    CssClass="btn btn-secondary w-100" OnClick="btnReset_Click"
                    CausesValidation="false" />
            </div>
        </div>
    </div>
</div>

<!-- TABLE VIEW -->
<div id="tableView">
    <div class="app-card">
        <div class="app-card-header">
            <h5>
                <i class="fas fa-list"></i>
                Projects
                <span class="tag-chip ml-2">
                    <asp:Literal ID="litCount" runat="server">0</asp:Literal> found
                </span>
            </h5>
        </div>
        <div style="overflow-x:auto;">
            <table class="app-table" id="projectTable">
                <thead>
                    <tr>
                        <th style="min-width:200px;">Project</th>
                        <th style="min-width:170px;">Assignee & Dept</th>
                        <th style="width:90px;">Priority</th>
                        <th style="width:110px;">Status</th>
                        <th style="min-width:130px;">Progress</th>
                        <th style="min-width:150px;">Dates</th>
                        <th style="width:80px;">Tasks</th>
                        <th style="width:90px;" class="text-center">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptProjects" runat="server">
                        <ItemTemplate>
                            <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue-row" : ""%>'>
                                <td>
                                    <a href='<%=ResolveUrl("~/Projects/ProjectDetails.aspx")%>?id=<%#Eval("ProjectID")%>'
                                       class="fw-700 text-dark d-block" style="font-size:13.5px;">
                                        <%#Eval("ProjectName")%>
                                    </a>
                                    <div class="d-flex align-items-center mt-1" style="gap:6px;">
                                        <code style="font-size:11px;color:var(--text-muted);background:#F1F5F9;padding:2px 6px;border-radius:4px;">
                                            <%#Eval("ProjectCode")%>
                                        </code>
                                        <asp:Panel runat="server" Visible='<%# Convert.ToBoolean(Eval("IsOverdue")) %>' CssClass="d-inline-block">
                                            <span class="overdue-indicator" style="margin-left:4px;">
                                                <i class="fas fa-exclamation-circle"></i> Overdue
                                            </span>
                                        </asp:Panel>
                                    </div>
                                </td>
                                <td>
                                    <div class="d-flex align-items-center mb-1" style="gap:7px;">
                                        <div class="user-avatar" style="width:24px;height:24px;font-size:10px;border-radius:6px;flex-shrink:0;">
                                            <%#GetInitials(Eval("CreatedByName"))%>
                                        </div>
                                        <span class="fs-12 fw-600 text-dark">
                                            <%#Eval("CreatedByName") != DBNull.Value ? Eval("CreatedByName").ToString() : "Unassigned"%>
                                        </span>
                                    </div>
                                    <div class="fs-11 text-muted"><i class="fas fa-building mr-1"></i><%#Eval("DeptName")%></div>
                                </td>
                                <td>
                                    <span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'>
                                        <%#Eval("Priority")%>
                                    </span>
                                </td>
                                <td>
                                    <span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'>
                                        <%#Eval("Status")%>
                                    </span>
                                </td>
                                <td>
                                    <div class="progress mb-1" style="height:6px;">
                                        <div class="progress-bar" <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                                    </div>
                                    <div class="fs-11" style="color:var(--text-muted);">
                                        <%#Eval("CompletionPercent")%>% complete
                                    </div>
                                </td>
                                <td>
                                    <div class="detail-meta" style="margin:0;font-size:12px;">
                                        <i class="far fa-calendar" style="color:var(--text-muted);"></i>
                                        <%#Convert.ToDateTime(Eval("StartDate")).ToString("dd MMM")%>
                                        <span style="color:var(--text-muted);">→</span>
                                        <span class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "fw-600 text-danger" : ""%>'>
                                            <%#Convert.ToDateTime(Eval("EndDate")).ToString("dd MMM yy")%>
                                        </span>
                                    </div>
                                </td>
                                <td>
                                    <span class="badge-status status-done"
                                          style="font-size:11px;padding:3px 8px;">
                                        <%#Eval("DoneTasks")%>/<%#Eval("TotalTasks")%>
                                    </span>
                                </td>
                                <td class="text-center">
                                    <div class="d-flex justify-content-center" style="gap:4px;">
                                        <a href='<%=ResolveUrl("~/Projects/ProjectDetails.aspx")%>?id=<%#Eval("ProjectID")%>'
                                           class="btn btn-xs btn-secondary" title="View Details">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <% if(IsManagerOrAbove){ %>
                                        <a href='<%=ResolveUrl("~/Projects/ProjectForm.aspx")%>?id=<%#Eval("ProjectID")%>'
                                           class="btn btn-xs btn-secondary" title="Edit">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <% } %>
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

<!-- CARD VIEW (hidden by default) -->
<div id="cardView" style="display:none;">
    <div class="row" id="cardGrid">
        <asp:Repeater ID="rptCards" runat="server">
            <ItemTemplate>
                <div class="col-xl-4 col-lg-6 col-md-6 mb-4">
                    <div class="app-card h-100"
                         <%# "style='border-top:3px solid " + GetPriorityColor(Eval("Priority").ToString()) + ";cursor:pointer;transition:all .25s ease;'" %>
                         data-url='<%# ResolveUrl("~/Projects/ProjectDetails.aspx") + "?id=" + Eval("ProjectID") %>'
                         onclick="window.location=this.getAttribute('data-url');"
                         onmouseover="this.style.transform='translateY(-4px)';this.style.boxShadow='var(--shadow-lg)'"
                         onmouseout="this.style.transform='';this.style.boxShadow=''">
                        <div class="app-card-body">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'>
                                    <%#Eval("Priority")%>
                                </span>
                                <span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'>
                                    <%#Eval("Status")%>
                                </span>
                            </div>
                            <div class="fw-700 mb-1" style="font-size:15px;color:var(--text-dark);line-height:1.4;">
                                <%#Eval("ProjectName")%>
                            </div>
                            <div class="fs-12 mb-3 d-flex align-items-center" style="color:var(--text-muted);gap:6px;">
                                <div class="user-avatar" style="width:20px;height:20px;font-size:9px;border-radius:4px;flex-shrink:0;">
                                    <%#GetInitials(Eval("CreatedByName"))%>
                                </div>
                                <span class="fw-600 text-dark" style="margin-right:4px;">
                                    <%#Eval("CreatedByName") != DBNull.Value ? Eval("CreatedByName").ToString() : "Unassigned"%>
                                </span>
                                <span>•</span>
                                <i class="fas fa-building"></i>
                                <%#Eval("DeptName")%>
                                <span>•</span>
                                <code style="font-size:11px;background:#F1F5F9;padding:1px 5px;border-radius:3px;">
                                    <%#Eval("ProjectCode")%>
                                </code>
                            </div>
                            <div class="progress mb-2" style="height:7px;">
                                <div class="progress-bar" <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                            </div>
                            <div class="d-flex justify-content-between fs-12" style="color:var(--text-muted);">
                                <span><strong style="color:var(--text-dark);"><%#Eval("CompletionPercent")%>%</strong> complete</span>
                                <span>Due: <%#Convert.ToDateTime(Eval("EndDate")).ToString("dd MMM yy")%></span>
                            </div>
                            <div class="d-flex justify-content-between mt-3 pt-3"
                                 style="border-top:1px solid var(--border);">
                                <span class="fs-12" style="color:var(--text-muted);display:flex;align-items:center;gap:5px;">
                                    <i class="fas fa-tasks"></i>
                                    <%#Eval("DoneTasks")%>/<%#Eval("TotalTasks")%> tasks
                                </span>
                                <asp:Panel runat="server" Visible='<%# Convert.ToBoolean(Eval("IsOverdue")) %>'>
                                    <span class="text-danger fs-12 fw-600" style="display:flex;align-items:center;gap:4px;">
                                        <i class="fas fa-exclamation-circle"></i>Overdue
                                    </span>
                                </asp:Panel>
                            </div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
$(document).ready(function () {
    // Only init DataTables if there are rows
    var rowCount = $('#projectTable tbody tr').length;
    if (rowCount > 0) {
        $('#projectTable').DataTable({
            pageLength: 15,
            order: [[0, 'asc']],
            columnDefs: [
                { orderable: false, targets: [4, 7] }  // Progress & Actions not sortable
            ],
            language: {
                search: '<i class="fas fa-search"></i> ',
                searchPlaceholder: 'Search projects...',
                emptyTable: 'No projects found.',
                zeroRecords: 'No matching projects found.'
            }
        });
    }

    // Restore preferred view
    var savedView = localStorage.getItem('projectView');
    if (savedView === 'card') setView('card');
});

function setView(v) {
    if (v === 'table') {
        $('#tableView').show(); $('#cardView').hide();
        $('#btnTableView').addClass('active'); $('#btnCardView').removeClass('active');
        localStorage.setItem('projectView', 'table');
    } else {
        $('#tableView').hide(); $('#cardView').show();
        $('#btnTableView').removeClass('active'); $('#btnCardView').addClass('active');
        localStorage.setItem('projectView', 'card');
    }
}
</script>
</asp:Content>
