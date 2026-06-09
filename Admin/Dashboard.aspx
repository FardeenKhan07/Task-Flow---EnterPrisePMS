<%@ Page Language="C#" CodeFile="Dashboard.aspx.cs" Inherits="Admin_Dashboard"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Unit Head Dashboard — Enterprise PM</asp:Content>
<asp:Content ID="cHead"  ContentPlaceHolderID="HeadContent"  runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
    <style>
        /* Override page-body just for this page to allow 100vh fitting */
        body { overflow: hidden; } /* Prevent main scrollbar */
        .page-body { padding: 16px 24px 0 24px; height: calc(100vh - var(--navbar-height)); display: flex; flex-direction: column; }
        
        .page-header { margin-bottom: 14px; flex-shrink: 0; }
        .page-header h2 { font-size: 20px; font-weight: 800; letter-spacing: -0.3px; }
        .page-title-sub { font-size: 12px; margin-top: 2px; }

        .dashboard-grid {
            flex: 1;
            display: grid;
            grid-template-columns: 320px 1fr 340px;
            grid-template-rows: auto minmax(0, 4fr) minmax(0, 5fr);
            gap: 16px;
            min-height: 0; /* allows children to scroll */
            padding-bottom: 16px;
        }

        /* Stats Row */
        .stats-row {
            grid-column: 1 / -1;
            display: grid;
            grid-template-columns: repeat(8, 1fr);
            gap: 12px;
        }

        .mini-stat {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(10px);
            border-radius: var(--radius-md);
            padding: 12px 16px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            display: flex;
            flex-direction: column;
            justify-content: center;
            position: relative;
            overflow: hidden;
            transition: all 0.2s ease;
        }
        .mini-stat:hover { transform: translateY(-2px); box-shadow: var(--shadow-md); }
        .mini-stat::before {
            content: ''; position: absolute; top: 0; left: 0; height: 100%; width: 4px;
            background: var(--primary);
        }
        .mini-stat.s-success::before { background: var(--success); }
        .mini-stat.s-warning::before { background: var(--warning); }
        .mini-stat.s-danger::before  { background: var(--danger); }
        .mini-stat.s-info::before    { background: var(--info); }
        .mini-stat.s-purple::before  { background: #8B5CF6; }

        .ms-val { font-size: 22px; font-weight: 800; color: var(--text-dark); line-height: 1; }
        .ms-label { font-size: 10.5px; text-transform: uppercase; color: var(--text-muted); font-weight: 700; margin-top: 6px; letter-spacing: 0.5px; }

        /* Dashboard Cards */
        .dash-card {
            background: #fff;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            box-shadow: 0 4px 15px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            min-height: 0; /* crucial for scrolling inside */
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
            position: relative;
        }
        .dash-card-body::-webkit-scrollbar { width: 4px; }
        .dash-card-body::-webkit-scrollbar-thumb { background: #CBD5E1; border-radius: 4px; }

        /* Grid Areas */
        .card-status { grid-column: 1; grid-row: 2; }
        .card-dept { grid-column: 2; grid-row: 2; }
        .card-overdue { grid-column: 3; grid-row: 2; }
        .card-table { grid-column: 1 / 3; grid-row: 3; }
        .card-activity { grid-column: 3; grid-row: 3; }

        /* Table Optimization */
        .app-table { margin-bottom: 0; position: relative; }
        .app-table thead { position: sticky; top: 0; z-index: 100; }
        .app-table thead th { padding: 10px 12px; font-size: 10.5px; background: #F8FAFC; box-shadow: 0 1px 0 var(--border); border: none; }
        .app-table tbody td { padding: 10px 12px; font-size: 12.5px; border-bottom: 1px solid #F1F5F9; }
        .app-table tbody tr:hover { background: #FAFBFF; }

        /* Overdue List Optimization */
        .overdue-list .list-group-item { border: none; border-bottom: 1px dashed var(--border); padding: 10px 0; }
        .overdue-list .list-group-item:last-child { border-bottom: none; }

        /* Activity Feed Optimization */
        .activity-feed { display: flex; flex-direction: column; gap: 14px; }
        .activity-item { display: flex; gap: 12px; font-size: 12.5px; }
        .activity-icon {
            width: 32px; height: 32px; border-radius: 8px;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0; font-size: 13px;
            background: #EEF2FF; color: var(--primary);
        }
        .activity-icon.create { background: #ECFDF5; color: var(--success); }
        .activity-icon.delete { background: #FFF1F2; color: var(--danger); }
        .activity-icon.update { background: #FFFBEB; color: var(--warning); }
        .activity-icon.login  { background: #F3F4F6; color: var(--text-mid); }
        .activity-content { flex: 1; min-width: 0; }
        .activity-text { color: var(--text-dark); line-height: 1.4; }
        .activity-time { font-size: 11px; color: var(--text-muted); margin-top: 4px; }
    </style>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- ── Page Header ──────────────────────────────────────────────── -->
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h2><i class="fas fa-th-large mr-2 text-primary"></i>Unit Head Dashboard</h2>
        <div class="page-title-sub text-muted">Enterprise-wide overview — All Departments</div>
    </div>
    <div class="d-flex gap-2">
        <a href="<%=ResolveUrl("~/Reports/Reports.aspx")%>" class="btn btn-outline-primary btn-sm">
            <i class="fas fa-chart-bar"></i> View Reports
        </a>
        <a href="<%=ResolveUrl("~/Projects/ProjectForm.aspx")%>" class="btn btn-primary btn-sm">
            <i class="fas fa-plus"></i> New Project
        </a>
    </div>
</div>

<div class="dashboard-grid">
    <!-- ── STATS ROW (8 Columns) ────────────────────────────────────────── -->
    <div class="stats-row">
        <div class="mini-stat s-primary fade-in-up">
            <div class="ms-val"><asp:Literal ID="litTotalProjects" runat="server">0</asp:Literal></div>
            <div class="ms-label">Total Projects</div>
        </div>
        <div class="mini-stat s-success fade-in-up">
            <div class="ms-val"><asp:Literal ID="litActiveProjects" runat="server">0</asp:Literal></div>
            <div class="ms-label">Active Projects</div>
        </div>
        <div class="mini-stat s-info fade-in-up">
            <div class="ms-val"><asp:Literal ID="litCompletedProjects" runat="server">0</asp:Literal></div>
            <div class="ms-label">Completed</div>
        </div>
        <div class="mini-stat s-warning fade-in-up">
            <div class="ms-val"><asp:Literal ID="litOnHoldProjects" runat="server">0</asp:Literal></div>
            <div class="ms-label">On Hold</div>
        </div>
        <div class="mini-stat s-purple fade-in-up">
            <div class="ms-val"><asp:Literal ID="litTotalTasks" runat="server">0</asp:Literal></div>
            <div class="ms-label">Total Tasks</div>
        </div>
        <div class="mini-stat s-danger fade-in-up">
            <div class="ms-val"><asp:Literal ID="litOverdueItems" runat="server">0</asp:Literal></div>
            <div class="ms-label">Overdue Items</div>
        </div>
        <div class="mini-stat s-info fade-in-up">
            <div class="ms-val"><asp:Literal ID="litTotalDepts" runat="server">0</asp:Literal></div>
            <div class="ms-label">Departments</div>
        </div>
        <div class="mini-stat s-success fade-in-up">
            <div class="ms-val"><asp:Literal ID="litTotalUsers" runat="server">0</asp:Literal></div>
            <div class="ms-label">Total Users</div>
        </div>
    </div>

    <!-- ── CARD: PROJECT STATUS ─────────────────────────────────────────── -->
    <div class="dash-card card-status">
        <div class="dash-card-header gradient-header">
            <h5><i class="fas fa-chart-pie"></i> Status</h5>
        </div>
        <div class="dash-card-body d-flex align-items-center justify-content-center">
            <div style="width:100%; max-width:240px;">
                <canvas id="projectStatusChart"></canvas>
            </div>
        </div>
    </div>

    <!-- ── CARD: DEPARTMENTS CHART ──────────────────────────────────────── -->
    <div class="dash-card card-dept">
        <div class="dash-card-header gradient-header">
            <h5><i class="fas fa-chart-bar"></i> Dept Overview</h5>
        </div>
        <div class="dash-card-body d-flex align-items-center">
            <canvas id="deptChart"></canvas>
        </div>
    </div>

    <!-- ── CARD: OVERDUE ITEMS ──────────────────────────────────────────── -->
    <div class="dash-card card-overdue">
        <div class="dash-card-header">
            <h5><i class="fas fa-exclamation-triangle text-danger"></i> Action Needed</h5>
            <a href="<%=ResolveUrl("~/Reports/Reports.aspx?type=overdue")%>" class="text-muted fs-12"><i class="fas fa-external-link-alt"></i></a>
        </div>
        <div class="dash-card-body p-3">
            <ul class="list-group list-group-flush overdue-list m-0">
                <asp:Repeater ID="rptOverdue" runat="server" OnItemDataBound="rptOverdue_ItemDataBound">
                    <ItemTemplate>
                        <li class="list-group-item d-flex justify-content-between align-items-start">
                            <div style="flex:1; min-width:0;">
                                <div class="fw-600 fs-13 text-truncate"><%#Eval("EntityName")%></div>
                                <div class="mt-1 d-flex align-items-center gap-2">
                                    <span class="badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>"><%#Eval("Priority")%></span>
                                    <span class="fs-11 text-muted text-truncate"><%#Eval("DeptName")%></span>
                                </div>
                            </div>
                            <span class="badge badge-danger ml-2 px-2 py-1 fs-11" style="white-space:nowrap; border-radius:4px;">
                                +<%#Eval("DaysOverdue")%>d
                            </span>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ul>
            <asp:Panel ID="pnlNoOverdue" runat="server" Visible="false" CssClass="text-center py-4">
                <i class="fas fa-check-circle text-success" style="font-size:28px;"></i>
                <div class="mt-2 fw-600 text-dark">All on track!</div>
                <div class="fs-12 text-muted">No overdue items found.</div>
            </asp:Panel>
        </div>
    </div>

    <!-- ── CARD: DEPT SUMMARY TABLE ─────────────────────────────────────── -->
    <div class="dash-card card-table">
        <div class="dash-card-header">
            <h5><i class="fas fa-building text-primary"></i> Department Execution</h5>
            <a href="<%=ResolveUrl("~/Admin/Departments.aspx")%>" class="text-muted fs-12"><i class="fas fa-external-link-alt"></i></a>
        </div>
        <div class="dash-card-body p-0">
            <table class="app-table w-100">
                <thead>
                    <tr>
                        <th>Department</th>
                        <th class="text-center">Projects</th>
                        <th class="text-center">Active</th>
                        <th class="text-center">Completed</th>
                        <th class="text-center">Team</th>
                        <th>Progress</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptDeptSummary" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div class="fw-600 text-dark"><%#Eval("DeptName")%></div>
                                    <div class="fs-11 text-muted"><%#Eval("DeptCode")%></div>
                                </td>
                                <td class="text-center fw-600"><%#Eval("TotalProjects")%></td>
                                <td class="text-center"><span class="badge-status status-active"><%#Eval("ActiveProjects")%></span></td>
                                <td class="text-center"><span class="badge-status status-completed"><%#Eval("CompletedProjects")%></span></td>
                                <td class="text-center"><%#Eval("TeamSize")%></td>
                                <td style="width: 140px;">
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="progress flex-grow-1" style="height:6px; background:#E2E8F0;">
                                            <div class="progress-bar bg-primary" data-pct="<%#Eval("AvgCompletion")%>"></div>
                                        </div>
                                        <span class="fs-11 fw-600 text-dark" style="min-width:30px; text-align:right;"><%#string.Format("{0:0}",Eval("AvgCompletion"))%>%</span>
                                    </div>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>

    <!-- ── CARD: RECENT ACTIVITY ────────────────────────────────────────── -->
    <div class="dash-card card-activity">
        <div class="dash-card-header">
            <h5><i class="fas fa-history text-primary"></i> Live Activity</h5>
            <a href="<%=ResolveUrl("~/Admin/ActivityLog.aspx")%>" class="text-muted fs-12"><i class="fas fa-external-link-alt"></i></a>
        </div>
        <div class="dash-card-body">
            <div class="activity-feed">
                <asp:Repeater ID="rptActivity" runat="server">
                    <ItemTemplate>
                        <div class="activity-item">
                            <div class="activity-icon <%#GetActivityIconClass(Eval("ActionType").ToString())%>">
                                <i class="fas <%#GetActivityIcon(Eval("ActionType").ToString())%>"></i>
                            </div>
                            <div class="activity-content">
                                <div class="activity-text">
                                    <span class="fw-600"><%#Eval("FullName") != DBNull.Value ? Eval("FullName") : "System"%></span>
                                    <%#Eval("Description")%>
                                </div>
                                <div class="activity-time">
                                    <i class="far fa-clock mr-1"></i><%#FormatTime(Eval("LoggedAt"))%>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>

</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
    // ── Project Status Donut Chart ───────────────────────────────
    var statusCtx = document.getElementById('projectStatusChart').getContext('2d');
    var projectStatusChart = new Chart(statusCtx, {
        type: 'doughnut',
        data: {
            labels: [<asp:Literal ID="litStatusLabels" runat="server"></asp:Literal>],
            datasets: [{
                data:            [<asp:Literal ID="litStatusData" runat="server"></asp:Literal>],
                backgroundColor: ['#6366F1','#10B981','#F59E0B','#8B5CF6','#EF4444'],
                borderWidth: 4,
                borderColor: '#fff',
                hoverBorderWidth: 5
            }]
        },
        options: {
            cutout: '68%',
            animation: { animateRotate: true, duration: 1200 },
            plugins: {
                legend: { position: 'bottom', labels: { padding: 16, font: { family: 'Inter', size: 11.5 }, boxWidth: 10, borderRadius: 3 } }
            }
        }
    });

    // ── Department Bar Chart with Gradients ──────────────────────
    var deptCtx  = document.getElementById('deptChart').getContext('2d');

    var gradActive    = deptCtx.createLinearGradient(0, 0, 0, 300);
    gradActive.addColorStop(0, 'rgba(16,185,129,0.9)');
    gradActive.addColorStop(1, 'rgba(16,185,129,0.35)');

    var gradCompleted = deptCtx.createLinearGradient(0, 0, 0, 300);
    gradCompleted.addColorStop(0, 'rgba(99,102,241,0.9)');
    gradCompleted.addColorStop(1, 'rgba(99,102,241,0.35)');

    var gradOnHold    = deptCtx.createLinearGradient(0, 0, 0, 300);
    gradOnHold.addColorStop(0, 'rgba(245,158,11,0.9)');
    gradOnHold.addColorStop(1, 'rgba(245,158,11,0.35)');

    var deptChart = new Chart(deptCtx, {
        type: 'bar',
        data: {
            labels: [<asp:Literal ID="litDeptLabels" runat="server"></asp:Literal>],
            datasets: [
                { label: 'Active',    data: [<asp:Literal ID="litDeptActive"    runat="server"></asp:Literal>], backgroundColor: gradActive,    borderRadius: 4, borderSkipped: false },
                { label: 'Completed', data: [<asp:Literal ID="litDeptCompleted" runat="server"></asp:Literal>], backgroundColor: gradCompleted, borderRadius: 4, borderSkipped: false },
                { label: 'On Hold',   data: [<asp:Literal ID="litDeptOnHold"    runat="server"></asp:Literal>], backgroundColor: gradOnHold,    borderRadius: 4, borderSkipped: false }
            ]
        },
        options: {
            responsive: true,
            animation: { duration: 1000, easing: 'easeOutQuart' },
            plugins: { legend: { position: 'bottom', labels: { font: { family: 'Inter', size: 11.5 }, boxWidth: 10, borderRadius: 3 } } },
            scales: {
                x: { stacked: false, grid: { display: false }, ticks: { font: { family: 'Inter', size: 11 } } },
                y: { beginAtZero: true, ticks: { stepSize: 1, font: { family: 'Inter', size: 11 } }, grid: { color: 'rgba(0,0,0,0.04)' } }
            }
        }
    });

    // ── Count-up animation for KPI mini-stats ────────────────────
    (function countUp() {
        document.querySelectorAll('.ms-val').forEach(function(el) {
            var target = parseInt(el.textContent.trim(), 10);
            if (isNaN(target) || target === 0) return;
            el.classList.add('counting');
            var start = 0, duration = 1100, startTime = null;
            el.textContent = '0';
            function step(ts) {
                if (!startTime) startTime = ts;
                var prog = Math.min((ts - startTime) / duration, 1);
                var eased = 1 - Math.pow(1 - prog, 3); // easeOutCubic
                el.textContent = Math.floor(eased * target);
                if (prog < 1) requestAnimationFrame(step);
                else { el.textContent = target; el.classList.remove('counting'); }
            }
            requestAnimationFrame(step);
        });
    })();

    // ── Set progress bar widths from data-pct ────────────────────
    document.querySelectorAll('.progress-bar[data-pct]').forEach(function(bar) {
        var pct = parseFloat(bar.dataset.pct) || 0;
        bar.style.transition = 'width 0.8s ease';
        setTimeout(function() { bar.style.width = pct + '%'; }, 300);
    });

    // ── Live badges on first 2 activity items ────────────────────
    document.querySelectorAll('.activity-item').forEach(function(item, i) {
        if (i < 2) {
            var timeEl = item.querySelector('.activity-time');
            if (timeEl) {
                var badge = document.createElement('span');
                badge.className = 'live-badge';
                badge.textContent = 'Live';
                timeEl.prepend(badge);
            }
        }
    });

    // ── Overdue severity color bars ──────────────────────────────
    document.querySelectorAll('.overdue-list .list-group-item').forEach(function(li) {
        var badge = li.querySelector('.badge-danger');
        if (!badge) return;
        var days = parseInt(badge.textContent.replace(/\D/g,''), 10) || 0;
        if (days >= 7)      li.classList.add('sev-high');
        else if (days >= 3) li.classList.add('sev-med');
        else                li.classList.add('sev-low');
    });
</script>
</asp:Content>
