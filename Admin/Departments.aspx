<%@ Page Language="C#" CodeFile="Departments.aspx.cs" Inherits="Admin_Departments"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">Departments — Enterprise PM</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-building mr-2 text-primary"></i>Department Management</h2>
        <div class="page-title-sub">Manage all company departments and assign managers</div>
    </div>
    <button type="button" class="btn btn-primary" data-toggle="modal" data-target="#deptModal" onclick="openAddModal()">
        <i class="fas fa-plus"></i> Add Department
    </button>
</div>

<!-- Department Cards Grid -->
<div class="row" id="deptGrid">
    <asp:Repeater ID="rptDepts" runat="server" OnItemCommand="rptDepts_ItemCommand">
        <ItemTemplate>
            <div class="col-lg-4 col-md-6 mb-4">
                <div class="app-card h-100" <%# "style='border-top:4px solid " + GetDeptColor(Eval("DeptCode").ToString()) + ";'" %>>
                    <div class="app-card-body">
                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div>
                                <div class="fw-700" style="font-size:16px;"><%#Eval("DeptName")%></div>
                                <span style="font-size:11px;font-weight:700;letter-spacing:1px;color:var(--text-light);text-transform:uppercase;"><%#Eval("DeptCode")%></span>
                            </div>
                            <asp:Panel runat="server" Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>'>
                                <span class="badge-status status-active"><i class="fas fa-circle" style="font-size:8px;"></i> Active</span>
                            </asp:Panel>
                            <asp:Panel runat="server" Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>'>
                                <span class="badge-status status-cancelled">Inactive</span>
                            </asp:Panel>
                        </div>

                        <div class="fs-13 text-muted mb-3" style="min-height:38px;"><%#Eval("Description")%></div>

                        <div class="row text-center mb-3" style="border-top:1px solid var(--border);padding-top:12px;">
                            <div class="col-4">
                                <div class="fw-700 text-primary" style="font-size:20px;"><%#Eval("TotalProjects")%></div>
                                <div class="fs-12 text-muted">Projects</div>
                            </div>
                            <div class="col-4">
                                <div class="fw-700 text-success" style="font-size:20px;"><%#Eval("TotalMembers")%></div>
                                <div class="fs-12 text-muted">Members</div>
                            </div>
                            <div class="col-4">
                                <div class="fw-700 text-warning" style="font-size:20px;"><%#Eval("ManagerID") != DBNull.Value ? "✓" : "—"%></div>
                                <div class="fs-12 text-muted">Manager</div>
                            </div>
                        </div>

                        <div class="d-flex align-items-center mb-3" style="background:var(--bg-light);padding:8px 12px;border-radius:var(--radius-sm);">
                            <div class="user-avatar mr-2" style="width:28px;height:28px;font-size:10px;background:var(--primary);">
                                <%#GetInitials(Eval("ManagerName"))%>
                            </div>
                            <div>
                                <div class="fs-12 fw-600"><%#Eval("ManagerName") != DBNull.Value ? Eval("ManagerName").ToString() : "No Manager"%></div>
                                <div class="fs-12 text-muted">Department Manager</div>
                            </div>
                        </div>

                        <div class="d-flex" style="gap:8px;">
                            <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn btn-sm btn-secondary flex-grow-1"
                                CommandName="Edit" CommandArgument='<%#Eval("DeptID")%>'>
                                <i class="fas fa-edit"></i> Edit
                            </asp:LinkButton>
                            <asp:LinkButton ID="btnToggle" runat="server" CssClass="btn btn-sm btn-warning"
                                CommandName="Toggle" CommandArgument='<%#Eval("DeptID").ToString() + "|" + Eval("IsActive").ToString()%>'
                                OnClientClick="return confirm('Toggle department status?');">
                                <i class="fas fa-power-off"></i>
                            </asp:LinkButton>
                        </div>
                    </div>
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>
</div>

<!-- Add/Edit Department Modal -->
<div class="modal fade" id="deptModal" tabindex="-1" role="dialog" aria-labelledby="deptModalLabel">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="deptModalLabel">Department</h5>
                <button type="button" class="close" data-dismiss="modal"><span>&times;</span></button>
            </div>
            <div class="modal-body">
                <asp:HiddenField ID="hfDeptID" runat="server" Value="0" />
                <asp:Panel ID="pnlDeptError" runat="server" Visible="false" CssClass="alert-banner alert-danger mb-3">
                    <i class="fas fa-exclamation-circle"></i><asp:Literal ID="litDeptError" runat="server" />
                </asp:Panel>
                <div class="form-group">
                    <label>Department Name <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtDeptName" runat="server" CssClass="form-control" placeholder="e.g. Civil Engineering" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDeptName" ErrorMessage="Name required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
                <div class="form-group">
                    <label>Department Code <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtDeptCode" runat="server" CssClass="form-control" placeholder="e.g. CIVIL" MaxLength="10" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDeptCode" ErrorMessage="Code required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                    <small class="text-muted">Short uppercase code (max 10 chars)</small>
                </div>
                <div class="form-group">
                    <label>Description</label>
                    <asp:TextBox ID="txtDeptDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="Brief description of this department..." MaxLength="500" />
                </div>
                <div class="form-group">
                    <label>Assign Manager</label>
                    <asp:DropDownList ID="ddlManager" runat="server" CssClass="form-control">
                        <asp:ListItem Value="">— No Manager —</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                <asp:Button ID="btnSaveDept" runat="server" Text="Save Department" CssClass="btn btn-primary" OnClick="btnSaveDept_Click" />
            </div>
        </div>
    </div>
</div>

</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
<script>
function openAddModal() {
    document.getElementById('<%= hfDeptID.ClientID %>').value = '0';
    document.getElementById('<%= txtDeptName.ClientID %>').value = '';
    document.getElementById('<%= txtDeptCode.ClientID %>').value = '';
    document.getElementById('<%= txtDeptDesc.ClientID %>').value = '';
    document.getElementById('deptModalLabel').textContent = 'Add Department';
}
// Auto-open modal on postback if there was a validation error
var autoOpen = '<%=ViewState["OpenModal"]%>';
if (autoOpen === 'True') { $(document).ready(function(){ $('#deptModal').modal('show'); }); }
</script>
</asp:Content>
