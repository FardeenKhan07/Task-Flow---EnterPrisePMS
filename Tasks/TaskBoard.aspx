<%@ Page Language="C#" CodeFile="TaskBoard.aspx.cs" Inherits="Tasks_TaskBoard"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Task Board — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-columns mr-2 text-primary"></i>Task Board</h2>
        <div class="page-title-sub">Drag-and-drop Kanban board</div>
    </div>
    <div class="d-flex" style="gap:8px;">
        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-control" style="width:220px;" OnSelectedIndexChanged="ddlProject_Changed" AutoPostBack="true">
            <asp:ListItem Value="0">All Projects</asp:ListItem>
        </asp:DropDownList>
        <asp:Panel ID="pnlAddBtn" runat="server">
            <a href="<%=ResolveUrl("~/Tasks/TaskForm.aspx")%>" class="btn btn-primary"><i class="fas fa-plus"></i> New Task</a>
        </asp:Panel>
    </div>
</div>

<!-- Summary Row -->
<div class="row mb-3">
    <div class="col-3">
        <div class="stat-card stat-primary" style="padding:12px 16px;">
            <div class="stat-value" style="font-size:20px;"><asp:Literal ID="litTodo" runat="server">0</asp:Literal></div>
            <div class="stat-label">To Do</div>
        </div>
    </div>
    <div class="col-3">
        <div class="stat-card stat-info" style="padding:12px 16px;">
            <div class="stat-value" style="font-size:20px;"><asp:Literal ID="litInProg" runat="server">0</asp:Literal></div>
            <div class="stat-label">In Progress</div>
        </div>
    </div>
    <div class="col-3">
        <div class="stat-card stat-warning" style="padding:12px 16px;">
            <div class="stat-value" style="font-size:20px;"><asp:Literal ID="litReview" runat="server">0</asp:Literal></div>
            <div class="stat-label">Under Review</div>
        </div>
    </div>
    <div class="col-3">
        <div class="stat-card stat-success" style="padding:12px 16px;">
            <div class="stat-value" style="font-size:20px;"><asp:Literal ID="litDone" runat="server">0</asp:Literal></div>
            <div class="stat-label">Done</div>
        </div>
    </div>
</div>

<!-- Kanban Board -->
<div class="kanban-board" id="kanbanBoard">

    <!-- To Do -->
    <div class="kanban-column kanban-col-todo" data-status="ToDo">
        <div class="kanban-column-header" style="border-bottom:2px solid var(--text-muted);">
            <h6>To Do</h6>
            <span class="kanban-count" id="countTodo"><asp:Literal ID="litTodoCol" runat="server">0</asp:Literal></span>
        </div>
        <div class="kanban-cards" id="colToDo">
            <asp:Repeater ID="rptTodo" runat="server">
                <ItemTemplate><%#BuildCard(Container.DataItem)%></ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

    <!-- In Progress -->
    <div class="kanban-column kanban-col-inprogress" data-status="InProgress">
        <div class="kanban-column-header" style="border-bottom:2px solid var(--primary);">
            <h6>In Progress</h6>
            <span class="kanban-count" id="countIP"><asp:Literal ID="litIPCol" runat="server">0</asp:Literal></span>
        </div>
        <div class="kanban-cards" id="colInProgress">
            <asp:Repeater ID="rptInProgress" runat="server">
                <ItemTemplate><%#BuildCard(Container.DataItem)%></ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

    <!-- Under Review -->
    <div class="kanban-column kanban-col-review" data-status="UnderReview">
        <div class="kanban-column-header" style="border-bottom:2px solid var(--warning);">
            <h6>Under Review</h6>
            <span class="kanban-count"><asp:Literal ID="litReviewCol" runat="server">0</asp:Literal></span>
        </div>
        <div class="kanban-cards" id="colUnderReview">
            <asp:Repeater ID="rptReview" runat="server">
                <ItemTemplate><%#BuildCard(Container.DataItem)%></ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

    <!-- Done -->
    <div class="kanban-column kanban-col-done" data-status="Done">
        <div class="kanban-column-header" style="border-bottom:2px solid var(--success);">
            <h6>Done</h6>
            <span class="kanban-count"><asp:Literal ID="litDoneCol" runat="server">0</asp:Literal></span>
        </div>
        <div class="kanban-cards" id="colDone">
            <asp:Repeater ID="rptDone" runat="server">
                <ItemTemplate><%#BuildCard(Container.DataItem)%></ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script src="https://cdnjs.cloudflare.com/ajax/libs/Sortable/1.15.0/Sortable.min.js"></script>
<script>
// ── Make Kanban columns sortable ─────────────────────────────────
var columns = ['colToDo','colInProgress','colUnderReview','colDone'];
var statuses = { colToDo:'ToDo', colInProgress:'InProgress', colUnderReview:'UnderReview', colDone:'Done' };

columns.forEach(function(colId) {
    Sortable.create(document.getElementById(colId), {
        group:     'kanban',
        animation: 200,
        handle:    '.kanban-card',
        ghostClass:'kanban-ghost',
        onEnd: function(evt) {
            var taskID   = evt.item.dataset.taskid;
            var newCol   = evt.to.id;
            var newStatus = statuses[newCol];
            if (!taskID || !newStatus) return;

            // AJAX call to update status
            $.post('<%=ResolveUrl("~/Handlers/TaskStatusHandler.ashx")%>', {
                taskID:    taskID,
                newStatus: newStatus
            }, function(data) {
                if (data.success) {
                    toastr.success('Task moved to ' + newStatus.replace(/([A-Z])/g,' $1').trim());
                    updateCounts();
                } else {
                    toastr.error('Failed to update task status.');
                    location.reload();
                }
            }, 'json').fail(function() { location.reload(); });
        }
    });
});

function updateCounts() {
    columns.forEach(function(colId) {
        var count = document.getElementById(colId).querySelectorAll('.kanban-card').length;
        var badge = document.getElementById(colId).previousElementSibling.querySelector('.kanban-count');
        if (badge) badge.textContent = count;
    });
}
</script>
</asp:Content>
