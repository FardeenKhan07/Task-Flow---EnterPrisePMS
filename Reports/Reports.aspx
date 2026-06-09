<%@ Page Language="C#" CodeFile="Reports.aspx.cs" Inherits="Reports_Reports"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Reports — Enterprise PM</asp:Content>
<asp:Content ID="cHead"  ContentPlaceHolderID="HeadContent"  runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-chart-bar mr-2 text-primary"></i>Reports &amp; Analytics</h2>
        <div class="page-title-sub">Data-driven insights across all departments</div>
    </div>
    <asp:Button ID="btnExport" runat="server" Text="Export CSV" CssClass="btn btn-secondary" OnClick="btnExport_Click" CausesValidation="false" />
</div>

<!-- ── Quick Summary Banner ──────────────────────────────────── -->
<div class="row mb-4">
    <div class="col-md-3">
        <div class="app-card p-3 border-0" style="background:linear-gradient(135deg,#EEF2FF,#E0E7FF); border-left:4px solid #6366F1 !important; border-radius:8px;">
            <div class="text-muted fs-11 fw-700 text-uppercase mb-1" style="letter-spacing:0.5px;">Total Projects</div>
            <div class="fs-24 fw-800 text-dark" style="line-height:1;"><%=PSData.Split(',').Sum(x => int.Parse(x==""?"0":x))%></div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="app-card p-3 border-0" style="background:linear-gradient(135deg,#ECFDF5,#D1FAE5); border-left:4px solid #10B981 !important; border-radius:8px;">
            <div class="text-muted fs-11 fw-700 text-uppercase mb-1" style="letter-spacing:0.5px;">Active Tasks</div>
            <div class="fs-24 fw-800 text-dark" style="line-height:1;"><%=TSData.Split(',').Take(3).Sum(x => int.Parse(x==""?"0":x))%></div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="app-card p-3 border-0" style="background:linear-gradient(135deg,#FFFBEB,#FEF3C7); border-left:4px solid #F59E0B !important; border-radius:8px;">
            <div class="text-muted fs-11 fw-700 text-uppercase mb-1" style="letter-spacing:0.5px;">Avg Completion</div>
            <div class="fs-24 fw-800 text-dark" style="line-height:1;"><%=DPData.Split(',').Length>0 && DPData!="" ? (int)DPData.Split(',').Average(x => float.Parse(x==""?"0":x)) : 0%>%</div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="app-card p-3 border-0" style="background:linear-gradient(135deg,#FFF1F2,#FFE4E6); border-left:4px solid #EF4444 !important; border-radius:8px;">
            <div class="text-muted fs-11 fw-700 text-uppercase mb-1" style="letter-spacing:0.5px;">Overdue Items</div>
            <div class="fs-24 fw-800 text-danger" style="line-height:1;"><%=rptOverdue.Items.Count%></div>
        </div>
    </div>
</div>

<!-- Report Type Tabs -->
<ul class="nav nav-tabs mb-4" id="reportTabs">
    <li class="nav-item"><a class="nav-link active" data-toggle="tab" href="#tabProgress"><i class="fas fa-tasks mr-1"></i>Project Progress</a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabPerformance"><i class="fas fa-user-check mr-1"></i>Employee Performance</a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabDept"><i class="fas fa-building mr-1"></i>Department Summary</a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabOverdue"><i class="fas fa-exclamation-triangle mr-1"></i>Overdue Report</a></li>
    <li class="nav-item"><a class="nav-link" data-toggle="tab" href="#tabTimeline"><i class="fas fa-chart-line mr-1"></i>Timeline</a></li>
</ul>

<!-- Filters -->
<div class="app-card mb-3">
    <div class="app-card-body py-3">
        <div class="row align-items-end">
            <div class="col-md-4">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Department</label>
                <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-control" OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="0">All Departments</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-4">
                <label style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--text-light);">Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control" OnSelectedIndexChanged="ApplyFilter" AutoPostBack="true">
                    <asp:ListItem Value="">All Statuses</asp:ListItem>
                    <asp:ListItem Value="Planning">Planning</asp:ListItem>
                    <asp:ListItem Value="Active">Active</asp:ListItem>
                    <asp:ListItem Value="OnHold">On Hold</asp:ListItem>
                    <asp:ListItem Value="Completed">Completed</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-4">
                <asp:Button ID="btnReset" runat="server" Text="Reset Filters" CssClass="btn btn-secondary w-100 mt-3" OnClick="btnReset_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
</div>

<!-- Professional Chart Row -->
<div class="row mb-4">
    <!-- Project Status Doughnut -->
    <div class="col-lg-4 mb-3 d-flex">
        <div class="app-card w-100 p-4 border-0" style="box-shadow:0 4px 20px rgba(0,0,0,0.03); border-radius:12px;">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h6 class="m-0 fw-700 text-dark" style="font-size:14px;"><i class="fas fa-chart-pie mr-2 text-primary"></i>Project Status</h6>
            </div>
            <div style="position:relative; height:240px; width:100%;">
                <canvas id="projStatusChart"></canvas>
            </div>
        </div>
    </div>
    <!-- Task Status Bar -->
    <div class="col-lg-4 mb-3 d-flex">
        <div class="app-card w-100 p-4 border-0" style="box-shadow:0 4px 20px rgba(0,0,0,0.03); border-radius:12px;">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h6 class="m-0 fw-700 text-dark" style="font-size:14px;"><i class="fas fa-chart-bar mr-2 text-success"></i>Task Progress</h6>
            </div>
            <div style="position:relative; height:240px; width:100%;">
                <canvas id="taskStatusChart"></canvas>
            </div>
        </div>
    </div>
    <!-- Dept Completion Bar (Only for Unit Head) -->
    <% if (SessionHelper.IsUnitHead) { %>
    <div class="col-lg-4 mb-3 d-flex">
        <div class="app-card w-100 p-4 border-0" style="box-shadow:0 4px 20px rgba(0,0,0,0.03); border-radius:12px;">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h6 class="m-0 fw-700 text-dark" style="font-size:14px;"><i class="fas fa-chart-line mr-2 text-warning"></i>Avg. Dept Completion</h6>
            </div>
            <div style="position:relative; height:240px; width:100%;">
                <canvas id="deptProgressChart"></canvas>
            </div>
        </div>
    </div>
    <% } %>
</div>

<div class="tab-content">

    <!-- Project Progress -->
    <div class="tab-pane fade show active" id="tabProgress">
        <div class="app-card">
            <div class="app-card-header"><h5><i class="fas fa-tasks mr-2"></i>Project Progress Report</h5></div>
            <div class="table-responsive">
                <table class="app-table" id="progressTable">
                    <thead>
                        <tr>
                            <th style="min-width:200px;">Project</th>
                            <th style="min-width:120px;">Department</th>
                            <th style="width:90px;">Priority</th>
                            <th style="width:110px;">Status</th>
                            <th style="min-width:130px;">Progress</th>
                            <th style="width:80px;">Tasks</th>
                            <th style="width:100px;">Overdue</th>
                            <th style="width:80px;">Duration</th>
                            <th style="width:100px;">Budget</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptProgress" runat="server">
                            <ItemTemplate>
                                <tr class='<%#Convert.ToBoolean(Eval("IsOverdue")) ? "overdue-row" : ""%>'>
                                    <td>
                                        <a href='<%=ResolveUrl("~/Projects/ProjectDetails.aspx")%>?id=<%#Eval("ProjectID")%>' class="fw-600 text-dark"><%#Eval("ProjectName")%></a>
                                        <div class="fs-12 text-muted"><%#Eval("ProjectCode")%></div>
                                    </td>
                                    <td class="fs-12"><%#Eval("DeptName")%></td>
                                    <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                                    <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                                    <td style="min-width:120px;">
                                        <div class="progress" style="height:6px;">
                                            <div class="progress-bar bg-primary" data-pct="<%#Eval("CompletionPercent")%>"></div>
                                        </div>
                                        <div class="fs-12 text-muted"><%#Eval("CompletionPercent")%>%</div>
                                    </td>
                                    <td class="fs-12"><%#Eval("DoneTasks")%>/<%#Eval("TotalTasks")%></td>
                                    <td><%#Convert.ToInt32(Eval("OverdueTasks")) > 0 ? $"<span class='text-danger fw-600'>{Eval("OverdueTasks")}</span>" : "0"%></td>
                                    <td class="fs-12"><%#Eval("DurationDays")%> days</td>
                                    <td class="fs-12"><%#Eval("Budget") != DBNull.Value ? "₹"+string.Format("{0:N0}",Eval("Budget")) : "—"%></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Employee Performance -->
    <div class="tab-pane fade" id="tabPerformance">
        <div class="app-card">
            <div class="app-card-header"><h5><i class="fas fa-user-check mr-2"></i>Employee Performance</h5></div>
            <div class="table-responsive">
                <table class="app-table" id="perfTable">
                    <thead>
                        <tr>
                            <th style="min-width:180px;">Employee</th>
                            <th style="min-width:120px;">Department</th>
                            <th style="width:90px;">Total</th>
                            <th style="width:90px;">Done</th>
                            <th style="width:90px;">In Prog</th>
                            <th style="width:80px;">Overdue</th>
                            <th style="width:90px;">Est. Hrs</th>
                            <th style="width:90px;">Actual Hrs</th>
                            <th style="min-width:130px;">Rate</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptPerformance" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td>
                                        <div class="fw-600"><%#Eval("FullName")%></div>
                                        <div class="fs-12 text-muted"><%#Eval("Email")%></div>
                                    </td>
                                    <td class="fs-12"><%#Eval("DeptName")%></td>
                                    <td class="fw-600"><%#Eval("TotalAssigned")%></td>
                                    <td><span class="badge-status status-done"><%#Eval("Completed")%></span></td>
                                    <td><%#Eval("InProgress")%></td>
                                    <td><%#Convert.ToInt32(Eval("Overdue")) > 0 ? $"<span class='text-danger fw-600'>{Eval("Overdue")}</span>" : "0"%></td>
                                    <td class="fs-12"><%#Eval("TotalEstHours")%>h</td>
                                    <td class="fs-12"><%#Eval("TotalActualHours")%>h</td>
                                    <td style="min-width:120px;">
                                        <div class="progress" style="height:6px;">
                                            <div class="progress-bar" data-pct="<%#Eval("CompletionRate")%>"></div>
                                        </div>
                                        <div class="fs-12 fw-600"><%#Eval("CompletionRate")%>%</div>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Department Summary -->
    <div class="tab-pane fade" id="tabDept">
        <div class="app-card">
            <div class="app-card-header"><h5><i class="fas fa-building mr-2"></i>Department Summary</h5></div>
            <div class="table-responsive">
                <table class="app-table" id="deptTable">
                    <thead>
                        <tr>
                            <th style="min-width:160px;">Department</th>
                            <th style="width:90px;">Total</th>
                            <th style="width:80px;">Active</th>
                            <th style="width:90px;">Completed</th>
                            <th style="width:80px;">On Hold</th>
                            <th style="width:80px;">Team</th>
                            <th style="width:80px;">Tasks</th>
                            <th style="width:100px;">Budget</th>
                            <th style="min-width:120px;">Avg Progress</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptDeptSummary" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="fw-700"><%#Eval("DeptName")%> <div class="fs-12 text-muted"><%#Eval("DeptCode")%></div></td>
                                    <td class="fw-700 text-primary"><%#Eval("TotalProjects")%></td>
                                    <td><span class="badge-status status-active"><%#Eval("ActiveProjects")%></span></td>
                                    <td><span class="badge-status status-completed"><%#Eval("CompletedProjects")%></span></td>
                                    <td><span class="badge-status status-onhold"><%#Eval("OnHoldProjects")%></span></td>
                                    <td><%#Eval("TeamSize")%></td>
                                    <td><%#Eval("DoneTasks")%>/<%#Eval("TotalTasks")%></td>
                                    <td class="fs-12"><%#Convert.ToDecimal(Eval("TotalBudget")) > 0 ? "₹"+string.Format("{0:N0}",Eval("TotalBudget")) : "—"%></td>
                                    <td style="min-width:100px;">
                                        <div class="progress" style="height:6px;">
                                            <div class="progress-bar bg-primary" data-pct="<%#string.Format("{0:0}",Eval("AvgCompletion"))%>"></div>
                                        </div>
                                        <div class="fs-12 text-muted"><%#string.Format("{0:0}",Eval("AvgCompletion"))%>%</div>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Overdue Report -->
    <div class="tab-pane fade" id="tabOverdue">
        <div class="app-card">
            <div class="app-card-header">
                <h5><i class="fas fa-exclamation-triangle mr-2 text-danger"></i>Overdue Items</h5>
            </div>
            <div class="table-responsive">
                <table class="app-table" id="overdueTable">
                    <thead>
                        <tr>
                            <th style="width:80px;">Type</th>
                            <th style="min-width:180px;">Name</th>
                            <th style="min-width:120px;">Department</th>
                            <th style="width:90px;">Priority</th>
                            <th style="width:110px;">Status</th>
                            <th style="width:110px;">Due Date</th>
                            <th style="width:100px;">Days Over</th>
                            <th style="min-width:130px;">Responsible</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptOverdue" runat="server">
                            <ItemTemplate>
                                <tr class="overdue-row">
                                    <td><span class="badge badge-secondary fs-11"><%#Eval("ItemType")%></span></td>
                                    <td class="fw-600"><%#Eval("EntityName")%></td>
                                    <td class="fs-12"><%#Eval("DeptName")%></td>
                                    <td><span class='badge-priority priority-<%#Eval("Priority").ToString().ToLower()%>'><%#Eval("Priority")%></span></td>
                                    <td><span class='badge-status status-<%#Eval("Status").ToString().ToLower()%>'><%#Eval("Status")%></span></td>
                                    <td class="text-danger fs-12 fw-600"><%#Convert.ToDateTime(Eval("DueDate")).ToString("dd MMM yyyy")%></td>
                                    <td><span class="badge badge-danger">+<%#Eval("DaysOverdue")%> days</span></td>
                                    <td class="fs-12"><%#Eval("ResponsiblePerson") != DBNull.Value ? Eval("ResponsiblePerson").ToString() : "—"%></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Timeline Tab (NEW) -->
    <div class="tab-pane fade" id="tabTimeline">
        <div class="app-card">
            <div class="app-card-header" style="background:linear-gradient(135deg,#0F172A,#1E1B4B);">
                <h5 style="color:#fff;"><i class="fas fa-chart-line mr-2" style="color:#A5B4FC;"></i>Monthly Project Completion Trend</h5>
            </div>
            <div class="app-card-body" style="height:380px;">
                <canvas id="timelineChart"></canvas>
            </div>
        </div>
    </div>

</div><!-- /tab-content -->

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
$(document).ready(function() {
    $('#progressTable,#perfTable,#deptTable,#overdueTable').DataTable({
        pageLength: 10,
        language: { search: '<i class="fas fa-search"></i>', searchPlaceholder: 'Search...' }
    });

    Chart.defaults.font.family = "'Inter', sans-serif";
    Chart.defaults.color = '#64748B';

    // \u2500\u2500 Project Status Doughnut \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    var psData = eval("[" + "<%=PSData%>" + "]");
    var psLabels = eval("[" + "<%=PSLabels%>" + "]");
    var ctxProj = document.getElementById('projStatusChart');
    if (ctxProj && psData.length > 0) {
        new Chart(ctxProj, {
            type: 'doughnut',
            data: {
                labels: psLabels,
                datasets: [{ data: psData,
                    backgroundColor: ['#6366F1','#10B981','#F59E0B','#3B82F6','#EF4444'],
                    borderWidth: 4, borderColor: '#fff', hoverBorderWidth: 5, borderRadius: 3
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                cutout: '72%',
                animation: { animateRotate: true, duration: 1200 },
                plugins: {
                    legend: { position: 'bottom', labels: { padding: 16, usePointStyle: true, boxWidth: 8, font: { size: 11.5 } } },
                    tooltip: { backgroundColor: '#1e293b', padding: 12, cornerRadius: 8 }
                }
            }
        });
    }

    // \u2500\u2500 Task Status Bar \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    var tsData = eval("[" + "<%=TSData%>" + "]");
    var tsLabels = eval("[" + "<%=TSLabels%>" + "]");
    var ctxTask = document.getElementById('taskStatusChart');
    if (ctxTask && tsData.length > 0) {
        var tsCtx = ctxTask.getContext('2d');
        var tsGrad = tsCtx.createLinearGradient(0,0,0,220);
        tsGrad.addColorStop(0, 'rgba(99,102,241,0.9)');
        tsGrad.addColorStop(1, 'rgba(99,102,241,0.3)');
        new Chart(ctxTask, {
            type: 'bar',
            data: {
                labels: tsLabels,
                datasets: [{ label: 'Tasks', data: tsData,
                    backgroundColor: ['#94A3B8','#6366F1','#F59E0B','#10B981'],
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
                    y: { beginAtZero: true, grid: { color: 'rgba(0,0,0,0.04)', drawBorder: false }, ticks: { stepSize: 1 } },
                    x: { grid: { display: false, drawBorder: false } }
                }
            }
        });
    }

    // \u2500\u2500 Dept Completion Horizontal Bar \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    var dpData = eval("[" + "<%=DPData%>" + "]");
    var dpLabels = eval("[" + "<%=DPLabels%>" + "]");
    var ctxDept = document.getElementById('deptProgressChart');
    if (ctxDept && dpData.length > 0) {
        var dpCtx = ctxDept.getContext('2d');
        var dpGrad = dpCtx.createLinearGradient(300, 0, 0, 0);
        dpGrad.addColorStop(0, 'rgba(99,102,241,0.9)');
        dpGrad.addColorStop(1, 'rgba(139,92,246,0.5)');
        new Chart(ctxDept, {
            type: 'bar',
            data: {
                labels: dpLabels,
                datasets: [{ label: 'Avg %', data: dpData,
                    backgroundColor: dpGrad, borderRadius: 4, borderSkipped: false
                }]
            },
            options: {
                indexAxis: 'y', responsive: true, maintainAspectRatio: false,
                animation: { duration: 1000, easing: 'easeOutQuart' },
                plugins: {
                    legend: { display: false },
                    tooltip: { backgroundColor: '#1e293b', padding: 12, cornerRadius: 8 }
                },
                scales: {
                    x: { max: 100, beginAtZero: true, grid: { color: 'rgba(0,0,0,0.04)', drawBorder: false } },
                    y: { grid: { display: false, drawBorder: false } }
                }
            }
        });
    }

    // \u2500\u2500 Timeline Line Chart (Monthly Completions) \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    var ctxTl = document.getElementById('timelineChart');
    if (ctxTl) {
        var tlCtx = ctxTl.getContext('2d');
        var tlGrad = tlCtx.createLinearGradient(0,0,0,350);
        tlGrad.addColorStop(0, 'rgba(99,102,241,0.3)');
        tlGrad.addColorStop(1, 'rgba(99,102,241,0.0)');
        new Chart(ctxTl, {
            type: 'line',
            data: {
                labels: typeof psLabels !== 'undefined' ? psLabels : eval("[" + "<%=PSLabels%>" + "]"),
                datasets: [{
                    label: 'Completed Projects',
                    data: typeof psData !== 'undefined' ? psData : eval("[" + "<%=PSData%>" + "]"),
                    borderColor: '#6366F1',
                    backgroundColor: tlGrad,
                    borderWidth: 2.5,
                    pointBackgroundColor: '#6366F1',
                    pointRadius: 5, pointHoverRadius: 7,
                    fill: true, tension: 0.4
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                animation: { duration: 1200 },
                plugins: {
                    legend: { position: 'top', labels: { boxWidth: 10, font: { size: 12 } } },
                    tooltip: { backgroundColor: '#1e293b', padding: 12, cornerRadius: 8, mode: 'index', intersect: false }
                },
                scales: {
                    x: { grid: { display: false, drawBorder: false } },
                    y: { beginAtZero: true, grid: { color: 'rgba(0,0,0,0.04)', drawBorder: false }, ticks: { stepSize: 1 } }
                }
            }
        });
    }

    // \u2500\u2500 Top Performer Badge \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    var perfTable = document.getElementById('perfTable');
    if (perfTable) {
        var maxRate = 0, topRow = null;
        perfTable.querySelectorAll('tbody tr').forEach(function(row) {
            var rateCell = row.cells[8];
            if (rateCell) {
                var rate = parseFloat(rateCell.textContent) || 0;
                if (rate > maxRate) { maxRate = rate; topRow = row; }
            }
        });
        if (topRow && maxRate > 0) {
            var nameCell = topRow.cells[0];
            var badge = document.createElement('span');
            badge.innerHTML = ' <i class="fas fa-trophy" style="color:#F59E0B;font-size:12px;" title="Top Performer"></i>';
            badge.style.marginLeft = '5px';
            nameCell.querySelector('.fw-600').appendChild(badge);
            topRow.style.background = 'linear-gradient(90deg, rgba(245,158,11,0.06), transparent)';
        }
    }

    // \u2500\u2500 Progress bars \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500
    document.querySelectorAll('.progress-bar[data-pct]').forEach(function(bar) {
        var pct = parseFloat(bar.getAttribute('data-pct')) || 0;
        bar.style.transition = 'width 0.8s ease';
        setTimeout(function() { bar.style.width = pct + '%'; }, 300);
        if (!bar.classList.contains('bg-primary') && !bar.classList.contains('bg-success') &&
            !bar.classList.contains('bg-warning') && !bar.classList.contains('bg-danger')) {
            bar.classList.add(pct >= 75 ? 'bg-success' : pct >= 50 ? 'bg-warning' : 'bg-danger');
        }
    });
});
</script>
</asp:Content>
