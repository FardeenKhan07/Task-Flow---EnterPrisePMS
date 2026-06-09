<%@ Page Language="C#" CodeFile="MyReport.aspx.cs" Inherits="Employee_MyReport"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">My Performance Report — Enterprise PM</asp:Content>
<asp:Content ID="cHead" ContentPlaceHolderID="HeadContent" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
    <style>
        /* ── Score Card ───────────────────────────────────────── */
        .score-card {
            background: linear-gradient(135deg, #0F172A 0%, #1E1B4B 50%, #312E81 100%);
            border-radius: var(--radius-lg);
            padding: 28px 32px;
            color: #fff;
            position: relative;
            overflow: hidden;
            display: flex;
            align-items: center;
            gap: 32px;
            margin-bottom: 24px;
        }
        .score-card::before {
            content: '';
            position: absolute;
            top: -40%; right: -10%;
            width: 320px; height: 320px;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(99,102,241,0.25) 0%, transparent 70%);
            pointer-events: none;
        }
        .score-card::after {
            content: '';
            position: absolute;
            bottom: -30%; left: 20%;
            width: 260px; height: 260px;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(139,92,246,0.15) 0%, transparent 70%);
            pointer-events: none;
        }
        .score-ring-wrap {
            flex-shrink: 0;
            position: relative;
            z-index: 1;
        }
        .score-ring-wrap canvas { display: block; }
        .score-center {
            position: absolute;
            top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            text-align: center;
            z-index: 2;
        }
        .score-center .sc-val {
            font-size: 28px; font-weight: 800; color: #fff; line-height: 1;
        }
        .score-center .sc-lbl {
            font-size: 10px; font-weight: 600; color: rgba(255,255,255,0.55);
            text-transform: uppercase; letter-spacing: 0.8px; margin-top: 3px;
        }
        .score-info { flex: 1; position: relative; z-index: 1; }
        .score-info h3 {
            font-size: 22px; font-weight: 800; color: #fff; margin-bottom: 6px;
        }
        .score-info p { color: rgba(255,255,255,0.6); font-size: 13px; margin-bottom: 20px; }
        .score-tier {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 18px;
            border-radius: 40px;
            font-size: 14px;
            font-weight: 700;
        }
        .score-tier.tier-a { background: rgba(16,185,129,0.25); color: #34D399; border: 1px solid rgba(16,185,129,0.3); }
        .score-tier.tier-b { background: rgba(245,158,11,0.25); color: #FCD34D; border: 1px solid rgba(245,158,11,0.3); }
        .score-tier.tier-c { background: rgba(239,68,68,0.25);  color: #FCA5A5; border: 1px solid rgba(239,68,68,0.3); }
        .score-stats {
            display: flex;
            gap: 24px;
            margin-top: 16px;
        }
        .sc-stat { text-align: center; }
        .sc-stat .v { font-size: 20px; font-weight: 800; color: #fff; }
        .sc-stat .l { font-size: 10px; color: rgba(255,255,255,0.5); text-transform: uppercase; letter-spacing: 0.5px; }

        /* ── Summary KPI Strip ────────────────────────────────── */
        .kpi-strip {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 24px;
        }
        .kpi-tile {
            background: #fff;
            border-radius: var(--radius-md);
            padding: 18px 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            display: flex;
            align-items: center;
            gap: 14px;
            position: relative;
            overflow: hidden;
            transition: all 0.2s ease;
        }
        .kpi-tile:hover { transform: translateY(-2px); box-shadow: var(--shadow-md); }
        .kpi-tile::after {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
        }
        .kpi-tile.kpi-primary::after { background: linear-gradient(90deg, #6366F1, #8B5CF6); }
        .kpi-tile.kpi-success::after { background: linear-gradient(90deg, #10B981, #06B6D4); }
        .kpi-tile.kpi-warning::after { background: linear-gradient(90deg, #F59E0B, #F97316); }
        .kpi-tile.kpi-danger::after  { background: linear-gradient(90deg, #EF4444, #EC4899); }
        .kpi-icon {
            width: 44px; height: 44px; border-radius: 10px;
            display: flex; align-items: center; justify-content: center; font-size: 18px; flex-shrink: 0;
        }
        .kpi-primary .kpi-icon { background: #EEF2FF; color: #6366F1; }
        .kpi-success .kpi-icon { background: #ECFDF5; color: #10B981; }
        .kpi-warning .kpi-icon { background: #FFFBEB; color: #F59E0B; }
        .kpi-danger  .kpi-icon { background: #FFF1F2; color: #EF4444; }
        .kpi-body .kv { font-size: 24px; font-weight: 800; color: var(--text-dark); line-height: 1; }
        .kpi-body .kl { font-size: 11px; text-transform: uppercase; color: var(--text-muted); font-weight: 700; letter-spacing: 0.5px; margin-top: 4px; }

        /* ── Charts row ───────────────────────────────────────── */
        .charts-row {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 20px;
            margin-bottom: 24px;
        }
        .chart-card {
            background: #fff;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
        }
        .chart-card-header {
            padding: 14px 18px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: linear-gradient(135deg, #0F172A, #1E1B4B);
        }
        .chart-card-header h5 {
            font-size: 13.5px; font-weight: 700; margin: 0; color: #fff;
            display: flex; align-items: center; gap: 8px;
        }
        .chart-card-header h5 i { color: #A5B4FC; }
        .chart-card-body { padding: 20px; }
    </style>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- ── Page Header ────────────────────────────────────────────── -->
<div class="page-header">
    <div>
        <h2><i class="fas fa-chart-line mr-2 text-primary"></i>My Performance Report</h2>
        <div class="page-title-sub text-muted">
            Personal productivity & task analytics — <asp:Literal ID="litPeriod" runat="server">All Time</asp:Literal>
        </div>
    </div>
    <a href="<%=ResolveUrl("~/Tasks/TaskList.aspx")%>" class="btn btn-outline-primary btn-sm">
        <i class="fas fa-tasks"></i> View All Tasks
    </a>
</div>

<!-- ── Performance Score Card ────────────────────────────────── -->
<div class="score-card fade-in-up">
    <div class="score-ring-wrap" style="width:130px;height:130px;position:relative;">
        <canvas id="scoreRingChart" width="130" height="130"></canvas>
        <div class="score-center">
            <div class="sc-val"><asp:Literal ID="litScoreVal" runat="server">0</asp:Literal>%</div>
            <div class="sc-lbl">Score</div>
        </div>
    </div>
    <div class="score-info">
        <h3><asp:Literal ID="litScoreGreeting" runat="server">Hello, Employee!</asp:Literal></h3>
        <p>Here's your personal performance breakdown. Keep pushing! 💪</p>
        <div class="d-flex align-items-center gap-3 flex-wrap">
            <asp:Literal ID="litScoreTier" runat="server">
                <span class="score-tier tier-b"><i class="fas fa-star"></i> Good</span>
            </asp:Literal>
            <div class="score-stats">
                <div class="sc-stat">
                    <div class="v"><asp:Literal ID="litScoreTotal" runat="server">0</asp:Literal></div>
                    <div class="l">Assigned</div>
                </div>
                <div class="sc-stat">
                    <div class="v"><asp:Literal ID="litScoreDone" runat="server">0</asp:Literal></div>
                    <div class="l">Done</div>
                </div>
                <div class="sc-stat">
                    <div class="v"><asp:Literal ID="litScoreOverdue" runat="server">0</asp:Literal></div>
                    <div class="l">Overdue</div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ── KPI Strip ─────────────────────────────────────────────── -->
<div class="kpi-strip">
    <div class="kpi-tile kpi-primary fade-in-up">
        <div class="kpi-icon"><i class="fas fa-clipboard-list"></i></div>
        <div class="kpi-body">
            <div class="kv"><asp:Literal ID="litKpiTotal" runat="server">0</asp:Literal></div>
            <div class="kl">Total Assigned</div>
        </div>
    </div>
    <div class="kpi-tile kpi-success fade-in-up">
        <div class="kpi-icon"><i class="fas fa-check-double"></i></div>
        <div class="kpi-body">
            <div class="kv"><asp:Literal ID="litKpiDone" runat="server">0</asp:Literal></div>
            <div class="kl">Completed</div>
        </div>
    </div>
    <div class="kpi-tile kpi-warning fade-in-up">
        <div class="kpi-icon"><i class="fas fa-spinner"></i></div>
        <div class="kpi-body">
            <div class="kv"><asp:Literal ID="litKpiInProgress" runat="server">0</asp:Literal></div>
            <div class="kl">In Progress</div>
        </div>
    </div>
    <div class="kpi-tile kpi-danger fade-in-up">
        <div class="kpi-icon"><i class="fas fa-fire"></i></div>
        <div class="kpi-body">
            <div class="kv"><asp:Literal ID="litKpiOverdue" runat="server">0</asp:Literal></div>
            <div class="kl">Overdue</div>
        </div>
    </div>
</div>

<!-- ── Charts Row ─────────────────────────────────────────────── -->
<div class="charts-row">
    <!-- Task Status Donut -->
    <div class="chart-card">
        <div class="chart-card-header">
            <h5><i class="fas fa-chart-pie"></i> Task Breakdown</h5>
        </div>
        <div class="chart-card-body d-flex align-items-center justify-content-center" style="height:240px;">
            <canvas id="taskDonutChart"></canvas>
        </div>
    </div>
    <!-- Weekly Timeline Bar -->
    <div class="chart-card">
        <div class="chart-card-header">
            <h5><i class="fas fa-chart-bar"></i> Weekly Completion Trend (Last 8 Weeks)</h5>
        </div>
        <div class="chart-card-body" style="height:240px;">
            <canvas id="weeklyChart"></canvas>
        </div>
    </div>
</div>

<!-- ── Full Task History ───────────────────────────────────────── -->
<div class="app-card">
    <div class="app-card-header">
        <h5><i class="fas fa-history"></i> My Complete Task History</h5>
        <span class="badge badge-primary" style="font-size:11px; padding:4px 10px; border-radius:10px;">
            <asp:Literal ID="litTaskCount" runat="server">0</asp:Literal> tasks
        </span>
    </div>
    <div class="table-responsive">
        <table class="app-table" id="myTasksTable">
            <thead>
                <tr>
                    <th style="min-width:200px;">Task</th>
                    <th style="min-width:140px;">Project</th>
                    <th style="width:90px;">Priority</th>
                    <th style="width:110px;">Status</th>
                    <th style="width:110px;">Due Date</th>
                    <th style="min-width:130px;">Progress</th>
                    <th style="width:90px;">Est. Hrs</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptAllTasks" runat="server">
                    <ItemTemplate>
                        <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue-row" : ""%>'>
                            <td>
                                <a href='<%=ResolveUrl("~/Tasks/TaskDetails.aspx")%>?id=<%#Eval("TaskID")%>'
                                   class="fw-600 text-dark"><%#Eval("TaskTitle")%></a>
                                <%#Convert.ToBoolean(Eval("IsOverdue")) ? "<span class='overdue-indicator ml-1'><i class='fas fa-exclamation-circle'></i> Overdue</span>" : ""%>
                            </td>
                            <td class="fs-12 text-muted"><%#Eval("ProjectName")%></td>
                            <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                            <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                            <td class="fs-12">
                                <%#Eval("DueDate") != DBNull.Value
                                    ? Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM yyyy")
                                    : "—"%>
                            </td>
                            <td style="min-width:120px;">
                                <div class="d-flex align-items-center gap-2">
                                    <div class="progress flex-grow-1" style="height:6px;">
                                        <div class="progress-bar bg-primary" data-pct="<%#Eval("CompletionPercent")%>"></div>
                                    </div>
                                    <span class="fs-11 fw-600"><%#Eval("CompletionPercent")%>%</span>
                                </div>
                            </td>
                            <td class="fs-12"><%#Eval("EstimatedHours") != DBNull.Value ? Eval("EstimatedHours") + "h" : "—"%></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
$(document).ready(function() {
    // DataTable
    $('#myTasksTable').DataTable({
        pageLength: 15,
        order: [[4, 'asc']],
        columnDefs: [{ targets: [5], orderable: false }],
        language: { search: '<i class="fas fa-search"></i>', searchPlaceholder: 'Search tasks...' }
    });

    Chart.defaults.font.family = "'Inter', sans-serif";
    Chart.defaults.color = '#64748B';

    // ── Score Ring ───────────────────────────────────────────────
    var score = parseInt('<asp:Literal ID="litScoreJS" runat="server">0</asp:Literal>', 10) || 0;
    var scoreColor = score >= 75 ? '#10B981' : score >= 40 ? '#F59E0B' : '#EF4444';
    new Chart(document.getElementById('scoreRingChart'), {
        type: 'doughnut',
        data: {
            datasets: [{
                data: [score, 100 - score],
                backgroundColor: [scoreColor, 'rgba(255,255,255,0.08)'],
                borderWidth: 0
            }]
        },
        options: {
            cutout: '78%',
            animation: { animateRotate: true, duration: 1400 },
            plugins: { legend: { display: false }, tooltip: { enabled: false } }
        }
    });

    // ── Task Status Donut ────────────────────────────────────────
    var donutLabels = [<asp:Literal ID="litDonutLabels" runat="server">'No Data'</asp:Literal>];
    var donutData   = [<asp:Literal ID="litDonutData"   runat="server">1</asp:Literal>];
    new Chart(document.getElementById('taskDonutChart'), {
        type: 'doughnut',
        data: {
            labels: donutLabels,
            datasets: [{
                data: donutData,
                backgroundColor: ['#94A3B8','#6366F1','#F59E0B','#10B981','#EF4444'],
                borderWidth: 4, borderColor: '#fff', hoverBorderWidth: 5
            }]
        },
        options: {
            cutout: '68%',
            animation: { animateRotate: true, duration: 1200 },
            plugins: {
                legend: { position: 'bottom', labels: { padding: 14, boxWidth: 10, font: { size: 11.5 } } },
                tooltip: { backgroundColor: '#1e293b', padding: 12, cornerRadius: 8 }
            }
        }
    });

    // ── Weekly Timeline Bar ──────────────────────────────────────
    var wkLabels = [<asp:Literal ID="litWeeklyLabels" runat="server">'W1'</asp:Literal>];
    var wkData   = [<asp:Literal ID="litWeeklyData"   runat="server">0</asp:Literal>];
    var wkCtx = document.getElementById('weeklyChart').getContext('2d');
    var wkGrad = wkCtx.createLinearGradient(0, 0, 0, 220);
    wkGrad.addColorStop(0, 'rgba(99,102,241,0.9)');
    wkGrad.addColorStop(1, 'rgba(139,92,246,0.3)');
    new Chart(wkCtx, {
        type: 'bar',
        data: {
            labels: wkLabels,
            datasets: [{
                label: 'Completed Tasks',
                data: wkData,
                backgroundColor: wkGrad,
                borderRadius: 6, borderSkipped: false
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            animation: { duration: 1000, easing: 'easeOutQuart' },
            plugins: {
                legend: { display: false },
                tooltip: { backgroundColor: '#1e293b', padding: 12, cornerRadius: 8 }
            },
            scales: {
                x: { grid: { display: false }, ticks: { font: { size: 11 } } },
                y: { beginAtZero: true, ticks: { stepSize: 1, font: { size: 11 } },
                     grid: { color: 'rgba(0,0,0,0.04)' } }
            }
        }
    });

    // ── Count-up KPI tiles ───────────────────────────────────────
    document.querySelectorAll('.kv').forEach(function(el) {
        var target = parseInt(el.textContent.trim(), 10);
        if (isNaN(target) || target === 0) return;
        var dur = 1000, st = null;
        el.textContent = '0';
        function step(ts) {
            if (!st) st = ts;
            var p = Math.min((ts - st) / dur, 1);
            var e = 1 - Math.pow(1 - p, 3);
            el.textContent = Math.floor(e * target);
            if (p < 1) requestAnimationFrame(step);
            else el.textContent = target;
        }
        requestAnimationFrame(step);
    });

    // ── Progress bars ────────────────────────────────────────────
    document.querySelectorAll('.progress-bar[data-pct]').forEach(function(bar) {
        var pct = parseFloat(bar.dataset.pct) || 0;
        bar.style.transition = 'width 0.8s ease';
        setTimeout(function() { bar.style.width = pct + '%'; }, 300);
    });
});
</script>
</asp:Content>
