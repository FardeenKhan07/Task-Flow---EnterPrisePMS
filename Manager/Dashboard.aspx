<%@ Page Language="C#" CodeFile="Dashboard.aspx.cs" Inherits="Manager_Dashboard"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Manager Dashboard — Enterprise PM</asp:Content>
<asp:Content ID="cHead"  ContentPlaceHolderID="HeadContent"  runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
    <style>
        /* Premium One-Eye-Shot Grid */
        body { overflow: hidden; }
        .page-body { padding: 16px 24px 0 24px; height: calc(100vh - var(--navbar-height)); display: flex; flex-direction: column; }
        
        .page-header { margin-bottom: 14px; flex-shrink: 0; }
        .page-header h2 { font-size: 20px; font-weight: 800; letter-spacing: -0.3px; }
        .page-title-sub { font-size: 12px; margin-top: 2px; }

        .dashboard-grid {
            flex: 1;
            display: grid;
            grid-template-columns: minmax(0, 1.4fr) minmax(0, 1fr);
            grid-template-rows: auto minmax(0, 4fr) minmax(0, 5fr);
            gap: 16px;
            min-height: 0; 
            padding-bottom: 16px;
        }

        /* Stats Row */
        .stats-row {
            grid-column: 1 / -1;
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
        }

        .mini-stat {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(10px);
            border-radius: var(--radius-md);
            padding: 16px 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            display: flex;
            align-items: center;
            gap: 16px;
            position: relative;
            overflow: hidden;
            transition: all 0.2s ease;
        }
        .mini-stat:hover { transform: translateY(-2px); box-shadow: var(--shadow-md); }
        .mini-stat::before {
            content: ''; position: absolute; top: 0; left: 0; height: 100%; width: 4px;
            background: var(--primary);
        }
        .mini-stat.s-primary::before { background: var(--primary); }
        .mini-stat.s-success::before { background: var(--success); }
        .mini-stat.s-warning::before { background: var(--warning); }
        .mini-stat.s-danger::before  { background: var(--danger); }

        .ms-icon {
            width: 46px; height: 46px; border-radius: 12px;
            display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0;
        }
        .s-primary .ms-icon { background: #EEF2FF; color: var(--primary); }
        .s-success .ms-icon { background: #ECFDF5; color: var(--success); }
        .s-warning .ms-icon { background: #FFFBEB; color: var(--warning); }
        .s-danger .ms-icon  { background: #FFF1F2; color: var(--danger); }

        .ms-info { flex: 1; }
        .ms-val { font-size: 24px; font-weight: 800; color: var(--text-dark); line-height: 1; margin-bottom: 4px; }
        .ms-label { font-size: 11px; text-transform: uppercase; color: var(--text-muted); font-weight: 700; letter-spacing: 0.5px; }

        /* Dashboard Cards */
        .dash-card {
            background: #fff;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            box-shadow: 0 4px 15px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            min-height: 0; 
        }
        .dash-card-header {
            padding: 12px 16px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(248, 250, 252, 0.5);
            border-radius: var(--radius-md) var(--radius-md) 0 0;
            flex-shrink: 0;
        }
        .dash-card-header h5 { font-size: 13.5px; margin: 0; font-weight: 700; color: var(--text-dark); display: flex; align-items: center; gap: 8px; }
        .dash-card-body {
            flex: 1;
            padding: 16px;
            overflow-y: auto;
        }
        .dash-card-body::-webkit-scrollbar { width: 4px; }
        .dash-card-body::-webkit-scrollbar-thumb { background: #CBD5E1; border-radius: 4px; }

        /* Areas */
        .card-workload  { grid-column: 1; grid-row: 2; }
        .card-status    { grid-column: 2; grid-row: 2; }
        .card-projects  { grid-column: 1; grid-row: 3; }
        .card-deadlines { grid-column: 2; grid-row: 3; }

        /* Table Optimization */
        .app-table { margin-bottom: 0; position: relative; }
        .app-table thead { position: sticky; top: 0; z-index: 100; }
        .app-table thead th { padding: 10px 12px; font-size: 10.5px; background: #F8FAFC; box-shadow: 0 1px 0 var(--border); border: none; }
        .app-table tbody td { padding: 10px 12px; font-size: 12.5px; border-bottom: 1px solid #F1F5F9; }
        
        .date-chip { padding: 4px 8px; border-radius: 4px; background: #F1F5F9; color: var(--text-mid); font-size: 11px; font-weight: 600; display: inline-flex; align-items: center; gap: 4px; }
        .date-chip.overdue { background: #FFF1F2; color: var(--danger); }
        .deadline-list .list-group-item { border: none; border-bottom: 1px dashed var(--border); padding: 10px 0; }
        .deadline-list .list-group-item:last-child { border-bottom: none; }
    </style>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- ── Page Header ──────────────────────────────────────────────── -->
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h2><i class="fas fa-th-large mr-2 text-primary"></i>Manager Dashboard</h2>
        <div class="page-title-sub text-muted">
            <asp:Literal ID="litDeptHeader" runat="server">Department Overview</asp:Literal>
        </div>
    </div>
    <div class="d-flex gap-2">
        <a href="<%=ResolveUrl("~/Reports/Reports.aspx")%>" class="btn btn-outline-primary btn-sm">
            <i class="fas fa-chart-bar"></i> View Reports
        </a>
        <a href="<%=ResolveUrl("~/Projects/ProjectForm.aspx")%>" class="btn btn-primary btn-sm">
            <i class="fas fa-plus"></i> New Project
        </a>
        <a href="<%=ResolveUrl("~/Tasks/TaskForm.aspx")%>" class="btn btn-secondary btn-sm">
            <i class="fas fa-plus"></i> New Task
        </a>
    </div>
</div>

<div class="dashboard-grid">
    <!-- ── STATS ROW ─────────────────────────────────────────────────── -->
    <div class="stats-row">
        <div class="mini-stat s-primary fade-in-up">
            <div class="ms-icon"><i class="fas fa-folder-open"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litTotalProjects" runat="server">0</asp:Literal></div>
                <div class="ms-label">Total Projects</div>
            </div>
        </div>
        <div class="mini-stat s-success fade-in-up">
            <div class="ms-icon"><i class="fas fa-play-circle"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litActiveProjects" runat="server">0</asp:Literal></div>
                <div class="ms-label">Active Projects</div>
            </div>
        </div>
        <div class="mini-stat s-warning fade-in-up">
            <div class="ms-icon"><i class="fas fa-tasks"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litOpenTasks" runat="server">0</asp:Literal></div>
                <div class="ms-label">Open Tasks</div>
            </div>
        </div>
        <div class="mini-stat s-danger fade-in-up">
            <div class="ms-icon"><i class="fas fa-fire"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litOverdueTasks" runat="server">0</asp:Literal></div>
                <div class="ms-label">Overdue Tasks</div>
            </div>
        </div>
    </div>

    <!-- ── CHARTS ────────────────────────────────────────────────────── -->
    <div class="dash-card card-workload">
        <div class="dash-card-header gradient-header">
            <h5><i class="fas fa-users"></i> Team Workload</h5>
        </div>
        <div class="dash-card-body d-flex align-items-center">
            <canvas id="workloadChart"></canvas>
        </div>
    </div>

    <div class="dash-card card-status">
        <div class="dash-card-header gradient-header">
            <h5><i class="fas fa-chart-pie"></i> Task Status</h5>
        </div>
        <div class="dash-card-body d-flex align-items-center justify-content-center">
            <div style="width:100%; max-width:240px;">
                <canvas id="taskStatusChart"></canvas>
            </div>
        </div>
    </div>

    <!-- ── LISTS ─────────────────────────────────────────────────────── -->
    <div class="dash-card card-projects">
        <div class="dash-card-header">
            <h5><i class="fas fa-folder text-primary"></i> My Projects</h5>
            <a href="<%=ResolveUrl("~/Projects/ProjectList.aspx")%>" class="text-muted fs-12"><i class="fas fa-external-link-alt"></i></a>
        </div>
        <div class="dash-card-body p-0">
            <table class="app-table w-100">
                <thead>
                    <tr>
                        <th>Project</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Progress</th>
                        <th>Due Date</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptProjects" runat="server">
                        <ItemTemplate>
                            <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "bg-red-50" : ""%>'>
                                <td>
                                    <a href='<%=ResolveUrl("~/Projects/ProjectDetails.aspx")%>?id=<%#Eval("ProjectID")%>'
                                       class="fw-600 text-dark"><%#Eval("ProjectName")%></a>
                                    <div class="fs-11 text-muted"><%#Eval("ProjectCode")%></div>
                                </td>
                                <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                                <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                                <td style="width: 120px;">
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="progress flex-grow-1" style="height:6px; background:#E2E8F0;">
                                            <div class="progress-bar bg-primary" <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                                        </div>
                                        <span class="fs-11 fw-600 text-dark" style="min-width:30px;"><%#Eval("CompletionPercent")%>%</span>
                                    </div>
                                </td>
                                <td>
                                    <span class='date-chip <%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue" : ""%>'>
                                        <i class="far fa-calendar"></i>
                                        <%#Convert.ToDateTime(Eval("EndDate")).ToString("dd MMM yyyy")%>
                                    </span>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>

    <div class="dash-card card-deadlines">
        <div class="dash-card-header">
            <h5><i class="fas fa-calendar-alt text-warning"></i> Upcoming Deadlines</h5>
            <span class="badge badge-warning text-white" style="font-size:10px;">Next 7 Days</span>
        </div>
        <div class="dash-card-body p-3">
            <ul class="list-group list-group-flush deadline-list m-0">
                <asp:Repeater ID="rptDeadlines" runat="server">
                    <ItemTemplate>
                        <li class="list-group-item d-flex justify-content-between align-items-start">
                            <div style="flex:1; min-width:0;">
                                <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                                   class="fw-600 fs-13 text-dark text-truncate d-block"><%#Eval("TaskTitle")%></a>
                                <div class="fs-11 text-muted mt-1 text-truncate">
                                    <%#Eval("ProjectName")%> &bull; <span class="fw-500"><%#Eval("AssigneeName")%></span>
                                </div>
                            </div>
                            <span class="date-chip ml-2" style="font-size:11px;">
                                <%#Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM")%>
                            </span>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ul>
            <asp:Panel ID="pnlNoDeadlines" runat="server" Visible="false" CssClass="text-center py-4">
                <i class="fas fa-calendar-check text-success" style="font-size:28px;"></i>
                <div class="mt-2 fw-600 text-dark">No upcoming deadlines</div>
                <div class="fs-12 text-muted">Your team is clear for the week.</div>
            </asp:Panel>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
    Chart.defaults.font.family = "'Inter', sans-serif";

    // ── Task Status Donut ───────────────────────────────────────────
    new Chart(document.getElementById('taskStatusChart'), {
        type: 'doughnut',
        data: {
            labels:   [<asp:Literal ID="litTaskStatusLabels" runat="server"></asp:Literal>],
            datasets: [{
                data: [<asp:Literal ID="litTaskStatusData" runat="server"></asp:Literal>],
                backgroundColor: ['#94A3B8','#6366F1','#F59E0B','#10B981'],
                borderWidth: 4, borderColor: '#fff', hoverBorderWidth: 5
            }]
        },
        options: {
            cutout:'68%',
            animation: { animateRotate: true, duration: 1200 },
            plugins:{ legend:{ position:'bottom', labels:{ padding:14, boxWidth:10, font:{ size:11.5 } } },
                      tooltip:{ backgroundColor:'#1e293b', padding:12, cornerRadius:8 } }
        }
    });

    // ── Team Workload Stacked Bar with Gradients ───────────────────
    var wlCtx = document.getElementById('workloadChart').getContext('2d');
    var gToDo = wlCtx.createLinearGradient(0,0,0,280);
    gToDo.addColorStop(0,'rgba(148,163,184,0.9)'); gToDo.addColorStop(1,'rgba(148,163,184,0.4)');
    var gIP   = wlCtx.createLinearGradient(0,0,0,280);
    gIP.addColorStop(0,'rgba(99,102,241,0.9)');    gIP.addColorStop(1,'rgba(99,102,241,0.4)');
    var gRev  = wlCtx.createLinearGradient(0,0,0,280);
    gRev.addColorStop(0,'rgba(245,158,11,0.9)');   gRev.addColorStop(1,'rgba(245,158,11,0.4)');

    new Chart(wlCtx, {
        type: 'bar',
        data: {
            labels: [<asp:Literal ID="litWorkloadLabels" runat="server"></asp:Literal>],
            datasets: [
                { label:'To Do',      data:[<asp:Literal ID="litWorkloadToDo"   runat="server"></asp:Literal>], backgroundColor:gToDo, borderRadius:4, borderSkipped:false },
                { label:'In Progress',data:[<asp:Literal ID="litWorkloadIP"     runat="server"></asp:Literal>], backgroundColor:gIP,   borderRadius:4, borderSkipped:false },
                { label:'Review',     data:[<asp:Literal ID="litWorkloadReview" runat="server"></asp:Literal>], backgroundColor:gRev,  borderRadius:4, borderSkipped:false }
            ]
        },
        options: {
            responsive:true,
            animation: { duration:1000, easing:'easeOutQuart' },
            plugins:{ legend:{ position:'bottom', labels:{ boxWidth:10, font:{ size:11.5 } } },
                      tooltip:{ backgroundColor:'#1e293b', padding:12, cornerRadius:8 } },
            scales:{ x:{ stacked:true, grid:{display:false} }, y:{ stacked:true, beginAtZero:true, grid:{ color:'rgba(0,0,0,0.04)' } } }
        }
    });

    // ── Count-up animation ─────────────────────────────────────────
    document.querySelectorAll('.ms-val').forEach(function(el) {
        var target = parseInt(el.textContent.trim(), 10);
        if (isNaN(target) || target === 0) return;
        var dur = 1000, st = null; el.textContent = '0';
        function step(ts) {
            if (!st) st = ts;
            var p = Math.min((ts-st)/dur,1), e = 1-Math.pow(1-p,3);
            el.textContent = Math.floor(e*target);
            if (p<1) requestAnimationFrame(step); else el.textContent = target;
        }
        requestAnimationFrame(step);
    });
</script>
</asp:Content>
