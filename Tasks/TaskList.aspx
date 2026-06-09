<%@ Page Language="C#" CodeFile="TaskList.aspx.cs" Inherits="Tasks_TaskList"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Task List — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-tasks mr-2" style="color:var(--primary);"></i>Task List</h2>
        <div class="page-title-sub">All tasks — filter by status, priority, or scope</div>
    </div>
    <div class="d-flex" style="gap:8px;">
        <a href="<%=ResolveUrl("~/Tasks/TaskBoard.aspx")%>" class="btn btn-secondary btn-sm">
            <i class="fas fa-columns"></i> Board View
        </a>
        <asp:Panel ID="pnlAddBtn" runat="server">
            <a href="<%=ResolveUrl("~/Tasks/TaskForm.aspx")%>" class="btn btn-primary btn-sm">
                <i class="fas fa-plus"></i> New Task
            </a>
        </asp:Panel>
    </div>
</div>

<!-- Filters -->
<div class="app-card mb-4">
    <div class="app-card-body" style="padding:16px 22px;">
        <div class="row align-items-end">
            <div class="col-lg-3 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control"
                    OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="">All Status</asp:ListItem>
                    <asp:ListItem Value="ToDo">To Do</asp:ListItem>
                    <asp:ListItem Value="InProgress">In Progress</asp:ListItem>
                    <asp:ListItem Value="UnderReview">Under Review</asp:ListItem>
                    <asp:ListItem Value="Done">Done</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-lg-3 col-md-6 mb-2">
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
            <div class="col-lg-3 col-md-6 mb-2">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;color:var(--text-muted);">Scope</label>
                <asp:DropDownList ID="ddlAssigned" runat="server" CssClass="form-control"
                    OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="all">All Tasks</asp:ListItem>
                    <asp:ListItem Value="mine">My Tasks</asp:ListItem>
                    <asp:ListItem Value="overdue">Overdue Only</asp:ListItem>
                </asp:DropDownList>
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

<div class="app-card">
    <div class="app-card-header">
        <h5>
            <i class="fas fa-list"></i>
            Tasks
            <span class="tag-chip ml-2">
                <asp:Literal ID="litCount" runat="server">0</asp:Literal> found
            </span>
        </h5>
    </div>
    <div style="overflow-x:auto;">
        <table class="app-table" id="taskTable">
            <thead>
                <tr>
                    <th style="min-width:200px;">Task</th>
                    <th style="min-width:150px;">Project</th>
                    <th style="min-width:130px;">Assignee</th>
                    <th style="width:90px;">Priority</th>
                    <th style="width:120px;">Status</th>
                    <th style="width:120px;">Due Date</th>
                    <th style="min-width:120px;">Progress</th>
                    <th style="width:80px;" class="text-center">Notes</th>
                    <th style="width:70px;" class="text-center">Action</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptTasks" runat="server">
                    <ItemTemplate>
                        <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue-row" : ""%>'>
                            <td>
                                <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                                   class="fw-600 text-dark d-block" style="font-size:13.5px;">
                                    <%#Eval("TaskTitle")%>
                                </a>
                                <asp:Panel runat="server" Visible='<%# Convert.ToBoolean(Eval("IsOverdue")) %>'>
                                    <span class="overdue-indicator mt-1">
                                        <i class="fas fa-exclamation-circle"></i> Overdue
                                    </span>
                                </asp:Panel>
                            </td>
                            <td>
                                <div class="fw-500 fs-13"><%#Eval("ProjectName")%></div>
                                <div class="fs-12" style="color:var(--text-muted);"><%#Eval("DeptName")%></div>
                            </td>
                            <td>
                                <div class="d-flex align-items-center" style="gap:7px;">
                                    <div class="user-avatar" style="width:26px;height:26px;font-size:9px;border-radius:7px;flex-shrink:0;">
                                        <%#GetInitials(Eval("AssigneeName"))%>
                                    </div>
                                    <span class="fs-12">
                                        <%#Eval("AssigneeName") != DBNull.Value ? Eval("AssigneeName").ToString() : "<em style='color:var(--text-muted)'>Unassigned</em>"%>
                                    </span>
                                </div>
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
                                <span class='date-chip <%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue" : ""%>'>
                                    <i class="far fa-calendar"></i>
                                    <%#Eval("DueDate") != DBNull.Value ? Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM yy") : "—"%>
                                </span>
                            </td>
                            <td>
                                <div class="progress mb-1" style="height:5px;">
                                    <div class="progress-bar"
                                         <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                                </div>
                                <div class="fs-11" style="color:var(--text-muted);">
                                    <%#Eval("CompletionPercent")%>%
                                </div>
                            </td>
                            <td class="text-center">
                                <span class="fs-12" style="color:var(--text-muted);display:flex;align-items:center;justify-content:center;gap:4px;">
                                    <i class="fas fa-comment"></i> <%#Eval("CommentCount")%>
                                </span>
                            </td>
                            <td class="text-center">
                                <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                                   class="btn btn-xs btn-secondary" title="View Details">
                                    <i class="fas fa-eye"></i>
                                </a>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="empty-state">
            <i class="fas fa-clipboard-list"></i>
            <h5>No tasks found</h5>
            <p>Try adjusting your filters or create a new task.</p>
        </asp:Panel>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
$(document).ready(function () {
    var rowCount = $('#taskTable tbody tr').length;
    if (rowCount > 0) {
        $('#taskTable').DataTable({
            pageLength: 20,
            order: [[5, 'asc'], [3, 'asc']],
            columnDefs: [
                { orderable: false, targets: [2, 6, 7, 8] }
            ],
            language: {
                search: '<i class="fas fa-search"></i> ',
                searchPlaceholder: 'Search tasks...',
                emptyTable: 'No tasks found.',
                zeroRecords: 'No matching tasks found.'
            }
        });
    }
});
</script>
</asp:Content>
