<%@ Page Language="C#" CodeFile="Dashboard.aspx.cs" Inherits="Employee_Dashboard"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">My Dashboard — Enterprise PM</asp:Content>
<asp:Content ID="cMain"  ContentPlaceHolderID="MainContent"  runat="server">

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
        grid-template-rows: auto minmax(0, 1fr);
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
    .mini-stat.s-warning::before { background: var(--warning); }
    .mini-stat.s-success::before { background: var(--success); }
    .mini-stat.s-danger::before  { background: var(--danger); }

    .ms-icon {
        width: 46px; height: 46px; border-radius: 12px;
        display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0;
    }
    .s-primary .ms-icon { background: #EEF2FF; color: var(--primary); }
    .s-warning .ms-icon { background: #FFFBEB; color: var(--warning); }
    .s-success .ms-icon { background: #ECFDF5; color: var(--success); }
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
    .card-tasks { grid-column: 1; grid-row: 2; }
    .card-due   { grid-column: 2; grid-row: 2; }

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

<!-- ── Page Header ──────────────────────────────────────────────── -->
<div class="page-header">
    <div>
        <h2>
            <i class="fas fa-smile-beam mr-2 text-primary"></i>
            Welcome, <asp:Literal ID="litName" runat="server">Employee</asp:Literal>!
        </h2>
        <div class="page-title-sub text-muted">Here's what's on your plate today</div>
    </div>
</div>

<div class="dashboard-grid">
    <!-- ── STATS ROW ─────────────────────────────────────────────────── -->
    <div class="stats-row">
        <div class="mini-stat s-primary fade-in-up">
            <div class="ms-icon"><i class="fas fa-clipboard-list"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litTotal" runat="server">0</asp:Literal></div>
                <div class="ms-label">Total Assigned</div>
            </div>
        </div>
        <div class="mini-stat s-warning fade-in-up">
            <div class="ms-icon"><i class="fas fa-spinner"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litInProgress" runat="server">0</asp:Literal></div>
                <div class="ms-label">In Progress</div>
            </div>
        </div>
        <div class="mini-stat s-success fade-in-up">
            <div class="ms-icon"><i class="fas fa-check-double"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litDone" runat="server">0</asp:Literal></div>
                <div class="ms-label">Completed</div>
            </div>
        </div>
        <div class="mini-stat s-danger fade-in-up">
            <div class="ms-icon"><i class="fas fa-fire"></i></div>
            <div class="ms-info">
                <div class="ms-val"><asp:Literal ID="litOverdue" runat="server">0</asp:Literal></div>
                <div class="ms-label">Overdue</div>
            </div>
        </div>
    </div>

    <!-- ── LISTS ─────────────────────────────────────────────────────── -->
    <div class="dash-card card-tasks">
        <div class="dash-card-header">
            <h5><i class="fas fa-tasks text-primary"></i> My Tasks</h5>
            <a href="<%=ResolveUrl("~/Tasks/TaskList.aspx")%>" class="text-muted fs-12"><i class="fas fa-external-link-alt"></i></a>
        </div>
        <div class="dash-card-body p-0">
            <table class="app-table w-100">
                <thead>
                    <tr>
                        <th>Task</th>
                        <th>Project</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Due</th>
                        <th>Progress</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptTasks" runat="server">
                        <ItemTemplate>
                            <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "bg-red-50" : ""%>'>
                                <td>
                                    <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                                       class="fw-600 text-dark"><%#Eval("TaskTitle")%></a>
                                </td>
                                <td class="fs-12 text-muted"><%#Eval("ProjectName")%></td>
                                <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                                <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                                <td>
                                    <span class='date-chip <%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue" : ""%>'>
                                        <i class="far fa-calendar"></i>
                                        <%#Eval("DueDate") != DBNull.Value ? Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM") : "—"%>
                                    </span>
                                </td>
                                <td style="width: 120px;">
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="progress flex-grow-1" style="height:6px; background:#E2E8F0;">
                                            <div class="progress-bar bg-primary" <%# "sty" + "le='width:" + Eval("CompletionPercent") + "%;'" %>></div>
                                        </div>
                                        <span class="fs-11 fw-600 text-dark" style="min-width:30px;"><%#Eval("CompletionPercent")%>%</span>
                                    </div>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
            <asp:Panel ID="pnlNoTasks" runat="server" Visible="false" CssClass="text-center py-4">
                <i class="fas fa-check-circle text-success" style="font-size:28px;"></i>
                <div class="mt-2 fw-600 text-dark">All caught up!</div>
                <div class="fs-12 text-muted">No tasks assigned to you yet.</div>
            </asp:Panel>
        </div>
    </div>

    <div class="dash-card card-due" style="display:flex;flex-direction:column;gap:0;min-height:0;">
        <!-- Task Status Mini Donut -->
        <div style="padding:14px 16px;border-bottom:1px solid var(--border);background:linear-gradient(135deg,#0F172A,#1E1B4B);border-radius:var(--radius-md) var(--radius-md) 0 0;flex-shrink:0;">
            <span style="font-size:13px;font-weight:700;color:#fff;display:flex;align-items:center;gap:8px;">
                <i class="fas fa-chart-pie" style="color:#A5B4FC;"></i> My Task Status
            </span>
        </div>
        <div style="padding:16px;display:flex;align-items:center;justify-content:center;flex-shrink:0;border-bottom:1px solid var(--border);">
            <canvas id="empDonutChart" width="180" height="180"></canvas>
        </div>
        <!-- Due Soon -->
        <div class="dash-card-header" style="border-radius:0;">
            <h5><i class="fas fa-bell text-warning"></i> Due Soon</h5>
            <span class="badge badge-warning text-white" style="font-size:10px;">Next 7 days</span>
        </div>
        <div class="dash-card-body p-3">
            <ul class="list-group list-group-flush deadline-list m-0">
                <asp:Repeater ID="rptDueSoon" runat="server">
                    <ItemTemplate>
                        <li class="list-group-item">
                            <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                               class="fw-600 fs-13 text-dark d-block"><%#Eval("TaskTitle")%></a>
                            <div class="d-flex justify-content-between align-items-center mt-1">
                                <span class="fs-11 text-muted"><%#Eval("ProjectName")%></span>
                                <span class="date-chip" style="font-size:11px;">
                                    <%#Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM")%>
                                </span>
                            </div>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ul>
            <asp:Panel ID="pnlNoDue" runat="server" Visible="false" CssClass="text-center py-4">
                <i class="fas fa-calendar-check text-success" style="font-size:28px;"></i>
                <div class="mt-2 fw-600 text-dark">No upcoming deadlines</div>
            </asp:Panel>
        </div>
    </div>
</div>
</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
<script>
    Chart.defaults.font.family = "'Inter', sans-serif";

    // ── Personal Task Donut ────────────────────────────────────────
    var empLabels = [<asp:Literal ID="litEmpDonutLabels" runat="server">'No Data'</asp:Literal>];
    var empData   = [<asp:Literal ID="litEmpDonutData"   runat="server">1</asp:Literal>];
    new Chart(document.getElementById('empDonutChart'), {
        type: 'doughnut',
        data: {
            labels: empLabels,
            datasets: [{ data: empData,
                backgroundColor: ['#94A3B8','#6366F1','#F59E0B','#10B981','#EF4444'],
                borderWidth: 4, borderColor: '#fff', hoverBorderWidth: 5 }]
        },
        options: {
            cutout: '68%',
            animation: { animateRotate: true, duration: 1200 },
            plugins: {
                legend: { position: 'bottom', labels: { padding:12, boxWidth:9, font:{ size:11 } } },
                tooltip: { backgroundColor:'#1e293b', padding:10, cornerRadius:8 }
            }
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

    // ── Progress bars ──────────────────────────────────────────────
    document.querySelectorAll('.progress-bar[data-pct]').forEach(function(bar) {
        var pct = parseFloat(bar.dataset.pct) || 0;
        bar.style.transition = 'width 0.8s ease';
        setTimeout(function() { bar.style.width = pct + '%'; }, 300);
    });
</script>
</asp:Content>
