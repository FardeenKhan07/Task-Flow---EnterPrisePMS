<%@ Page Language="C#" CodeFile="ProjectDetails.aspx.cs" Inherits="Projects_ProjectDetails"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="litTitle" runat="server">Project Details</asp:Literal> — Enterprise PM
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- ── Top Info Bar ────────────────────────────────────────────── -->
<div class="page-header mb-3">
    <div style="flex:1;">
        <div class="d-flex align-items-center gap-2 mb-1">
            <span class='badge-priority priority-<asp:Literal ID="litPriorityClass" runat="server"></asp:Literal>'>
                <asp:Literal ID="litPriority" runat="server"></asp:Literal>
            </span>
            <span class='badge-status status-<asp:Literal ID="litStatusClass" runat="server"></asp:Literal>'>
                <asp:Literal ID="litStatus" runat="server"></asp:Literal>
            </span>
            <code class="fs-12" style="color:var(--text-light);"><asp:Literal ID="litCode" runat="server"></asp:Literal></code>
        </div>
        <h2 style="margin-bottom:4px;"><asp:Literal ID="litProjectName" runat="server">Project</asp:Literal></h2>
        <div class="d-flex align-items-center" style="gap:16px;font-size:13px;color:var(--text-light);">
            <span><i class="fas fa-building mr-1"></i><asp:Literal ID="litDeptName" runat="server"></asp:Literal></span>
            <span><i class="fas fa-user mr-1"></i>Created by <asp:Literal ID="litCreatedBy" runat="server"></asp:Literal></span>
            <span><i class="far fa-calendar mr-1"></i><asp:Literal ID="litDates" runat="server"></asp:Literal></span>
        </div>
    </div>
    <div class="d-flex" style="gap:8px;">
        <asp:Panel ID="pnlEditBtn" runat="server">
            <a href='#' id="editLink" runat="server" class="btn btn-secondary btn-sm">
                <i class="fas fa-edit"></i> Edit
            </a>
        </asp:Panel>
        <a href="<%=ResolveUrl("~/Projects/ProjectList.aspx")%>" class="btn btn-secondary btn-sm"><i class="fas fa-arrow-left"></i> Back</a>
    </div>
</div>

<!-- ── Progress Bar ─────────────────────────────────────────────── -->
<div class="app-card mb-4">
    <div class="app-card-body py-3">
        <div class="d-flex justify-content-between align-items-center mb-2">
            <span class="fw-600 fs-13">Overall Progress</span>
            <span class="fw-700 text-primary" style="font-size:18px;"><asp:Literal ID="litPct" runat="server">0</asp:Literal>%</span>
        </div>
        <div class="progress progress-lg">
            <div class="progress-bar bg-primary" id="mainProgress" runat="server" style="width:0%"></div>
        </div>
        <div class="row mt-3 text-center">
            <div class="col-3">
                <div class="fw-700 text-primary" style="font-size:20px;"><asp:Literal ID="litTotalTasks" runat="server">0</asp:Literal></div>
                <div class="fs-12 text-muted">Total Tasks</div>
            </div>
            <div class="col-3">
                <div class="fw-700 text-success" style="font-size:20px;"><asp:Literal ID="litDoneTasks" runat="server">0</asp:Literal></div>
                <div class="fs-12 text-muted">Done</div>
            </div>
            <div class="col-3">
                <div class="fw-700 text-warning" style="font-size:20px;"><asp:Literal ID="litIPTasks" runat="server">0</asp:Literal></div>
                <div class="fs-12 text-muted">In Progress</div>
            </div>
            <div class="col-3">
                <div class="fw-700 text-muted" style="font-size:20px;"><asp:Literal ID="litBudget" runat="server">—</asp:Literal></div>
                <div class="fs-12 text-muted">Budget</div>
            </div>
        </div>
    </div>
</div>

<!-- ── Status Quick Update ───────────────────────────────────────── -->
<asp:Panel ID="pnlStatusUpdate" runat="server" CssClass="app-card mb-4">
    <div class="app-card-body py-3">
        <div class="d-flex align-items-center" style="gap:12px;">
            <span class="fs-13 fw-600">Update Status:</span>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control" style="width:160px;">
                <asp:ListItem Value="Planning">Planning</asp:ListItem>
                <asp:ListItem Value="Active">Active</asp:ListItem>
                <asp:ListItem Value="OnHold">On Hold</asp:ListItem>
                <asp:ListItem Value="Completed">Completed</asp:ListItem>
                <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
            </asp:DropDownList>
            <asp:Button ID="btnUpdateStatus" runat="server" Text="Update" CssClass="btn btn-primary btn-sm" OnClick="btnUpdateStatus_Click" />
        </div>
    </div>
</asp:Panel>

<!-- ── Tab Navigation ────────────────────────────────────────────── -->
<ul class="nav nav-tabs mb-3" id="projectTabs">
    <li class="nav-item"><a class="nav-link active" data-toggle="tab" href="#tabTasks">
        <i class="fas fa-tasks mr-1"></i>Tasks <span class="badge badge-primary ml-1"><asp:Literal ID="litTaskCount" runat="server">0</asp:Literal></span>
    </a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabFiles">
        <i class="fas fa-paperclip mr-1"></i>Files <span class="badge badge-secondary ml-1"><asp:Literal ID="litFileCount" runat="server">0</asp:Literal></span>
    </a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabDesc">
        <i class="fas fa-info-circle mr-1"></i>Description
    </a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabGantt">
        <i class="fas fa-stream mr-1"></i>Gantt
    </a></li>
</ul>

<div class="tab-content">

    <!-- Tasks Tab -->
    <div class="tab-pane fade show active" id="tabTasks">
        <div class="app-card">
            <div class="app-card-header">
                <h5><i class="fas fa-tasks mr-2"></i>Task List</h5>
                <asp:Panel ID="pnlAddTask" runat="server">
                    <a href='#' id="addTaskLink" runat="server" class="btn btn-primary btn-sm">
                        <i class="fas fa-plus"></i> Add Task
                    </a>
                </asp:Panel>
            </div>
            <div class="p-0">
                <table class="app-table" id="taskTable">
                    <thead>
                        <tr>
                            <th style="min-width:180px;">Task</th>
                            <th style="min-width:130px;">Assignee</th>
                            <th style="width:90px;">Priority</th>
                            <th style="width:120px;">Status</th>
                            <th style="width:120px;">Due Date</th>
                            <th style="min-width:110px;">Progress</th>
                            <th style="width:60px;"></th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptTasks" runat="server">
                            <ItemTemplate>
                                <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue-row" : ""%>'>
                                    <td>
                                        <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>' class="fw-600 text-dark">
                                            <%#Eval("TaskTitle")%>
                                        </a>
                                    </td>
                                    <td>
                                        <div class="d-flex align-items-center gap-1">
                                            <div class="user-avatar" style="width:22px;height:22px;font-size:9px;">
                                                <%#GetInitials(Eval("AssigneeName"))%>
                                            </div>
                                            <span class="fs-12"><%#Eval("AssigneeName") != DBNull.Value ? Eval("AssigneeName").ToString() : "Unassigned"%></span>
                                        </div>
                                    </td>
                                    <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                                    <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                                    <td>
                                        <span class='date-chip <%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue" : ""%>'>
                                            <i class="far fa-calendar"></i>
                                            <%#Eval("DueDate") != DBNull.Value ? Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM yy") : "—"%>
                                        </span>
                                    </td>
                                    <td style="min-width:80px;">
                                        <div class="progress" style="height:5px;">
                                            <div class="progress-bar bg-primary" <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                                        </div>
                                    </td>
                                    <td>
                                        <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>' class="btn btn-xs btn-secondary">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Files Tab -->
    <div class="tab-pane fade" id="tabFiles">
        <div class="app-card">
            <div class="app-card-header">
                <h5><i class="fas fa-paperclip mr-2"></i>Project Documents</h5>
                <asp:Panel ID="pnlUploadBtn" runat="server">
                    <button type="button" class="btn btn-primary btn-sm" data-toggle="modal" data-target="#uploadModal">
                        <i class="fas fa-upload"></i> Upload File
                    </button>
                </asp:Panel>
            </div>
            <div class="app-card-body">
                <asp:Repeater ID="rptFiles" runat="server" OnItemCommand="rptFiles_ItemCommand">
                    <HeaderTemplate><div class="row"></HeaderTemplate>
                    <ItemTemplate>
                        <div class="col-md-6 mb-3">
                            <div class="d-flex align-items-center p-3" style="background:var(--bg-light);border-radius:var(--radius-md);border:1px solid var(--border);">
                                <i class='<%#FileHelper.GetFileIcon(Eval("FileName").ToString())%> fa-2x mr-3'></i>
                                <div style="flex:1;min-width:0;">
                                    <div class="fw-600 fs-13 text-truncate"><%#Eval("FileName")%></div>
                                    <div class="fs-12 text-muted">
                                        <%#FileHelper.FormatFileSize(Convert.ToInt64(Eval("FileSize")))%> •
                                        <%#Eval("UploadedByName")%> •
                                        <%#Convert.ToDateTime(Eval("UploadedAt")).ToString("dd MMM yy")%>
                                    </div>
                                </div>
                                <div class="d-flex" style="gap:6px;">
                                    <a href='<%=ResolveUrl("~/Handlers/FileDownload.ashx")%>?aid=<%#Eval("AttachmentID")%>&type=project' class="btn btn-xs btn-secondary">
                                        <i class="fas fa-download"></i>
                                    </a>
                                    <asp:LinkButton runat="server" CssClass="btn btn-xs btn-danger" CommandName="DelFile"
                                        CommandArgument='<%#Eval("AttachmentID").ToString() + "|" + Eval("FilePath")%>'
                                        OnClientClick="return confirm('Delete this file?');">
                                        <i class="fas fa-trash"></i>
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoFiles" runat="server" Visible="false" CssClass="empty-state">
                    <i class="fas fa-folder-open"></i><h5>No files uploaded</h5>
                    <p>Upload project documents for team reference.</p>
                </asp:Panel>
            </div>
        </div>
    </div>

    <!-- Description Tab -->
    <div class="tab-pane fade" id="tabDesc">
        <div class="app-card">
            <div class="app-card-header"><h5><i class="fas fa-info-circle mr-2"></i>Project Description</h5></div>
            <div class="app-card-body">
                <p style="line-height:1.8;color:var(--text-mid);">
                    <asp:Literal ID="litDescription" runat="server">No description provided.</asp:Literal>
                </p>
            </div>
        </div>
    </div>

    <!-- Gantt Tab -->
    <div class="tab-pane fade" id="tabGantt">
        <div class="app-card">
            <div class="app-card-header">
                <h5><i class="fas fa-stream mr-2"></i>Gantt Chart</h5>
                <a href='#' id="ganttFullLink" runat="server" class="btn btn-sm btn-secondary">Full View</a>
            </div>
            <div style="padding:16px;">
                <div id="gantt_here" style="width:100%;height:400px;"></div>
            </div>
        </div>
    </div>

</div>

<!-- Upload File Modal -->
<div class="modal fade" id="uploadModal" tabindex="-1" role="dialog">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Upload Project File</h5>
                <button type="button" class="close" data-dismiss="modal"><span>&times;</span></button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Select File (Max 10MB)</label>
                    <asp:FileUpload ID="fuProjectFile" runat="server" CssClass="form-control-file" />
                    <small class="text-muted">Allowed: PDF, DOC, XLS, PNG, JPG, ZIP, etc.</small>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                <asp:Button ID="btnUpload" runat="server" Text="Upload" CssClass="btn btn-primary" OnClick="btnUpload_Click" />
            </div>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
    <link rel="stylesheet" href="https://cdn.dhtmlx.com/gantt/edge/dhtmlxgantt.css" />
    <script src="https://cdn.dhtmlx.com/gantt/edge/dhtmlxgantt.js"></script>
<script>
$(document).ready(function () {
    $('#taskTable').DataTable({ pageLength: 10, order: [[3,'asc']], columnDefs: [{ orderable: false, targets: [6] }] });

    // Init Gantt on tab open
    $('a[href="#tabGantt"]').on('shown.bs.tab', function () {
        initGantt();
    });
});

function initGantt() {
    gantt.config.date_format = "%Y-%m-%d";
    gantt.config.scale_unit  = "week";
    gantt.config.step        = 1;
    gantt.config.date_scale  = "%d %M";
    gantt.config.columns     = [
        { name: 'text', label: 'Task Name', width: 200, tree: true },
        { name: 'start_date', label: 'Start', align: 'center', width: 90 },
        { name: 'duration', label: 'Days', align: 'center', width: 50 }
    ];
    gantt.config.readonly = true;

    var tasks = { data: [<asp:Literal ID="litGanttData" runat="server"></asp:Literal>] };
    gantt.init("gantt_here");
    gantt.parse(tasks);
}
</script>
</asp:Content>
