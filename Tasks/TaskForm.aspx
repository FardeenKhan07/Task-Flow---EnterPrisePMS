<%@ Page Language="C#" CodeFile="TaskForm.aspx.cs" Inherits="Tasks_TaskForm"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="litTitle" runat="server">New Task</asp:Literal> — Enterprise PM
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    <div>
        <h2><i class="fas fa-plus-circle mr-2 text-primary"></i><asp:Literal ID="litHeading" runat="server">Create New Task</asp:Literal></h2>
    </div>
    <a href="<%=ResolveUrl("~/Tasks/TaskList.aspx")%>" class="btn btn-secondary"><i class="fas fa-arrow-left"></i> Back</a>
</div>

<div class="row">
<div class="col-lg-8">
<div class="app-card">
    <div class="app-card-header"><h5><i class="fas fa-clipboard mr-2"></i>Task Details</h5></div>
    <div class="app-card-body">

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger mb-3">
            <i class="fas fa-exclamation-circle"></i><asp:Literal ID="litError" runat="server" />
        </asp:Panel>

        <asp:HiddenField ID="hfTaskID" runat="server" Value="0" />

        <div class="form-group">
            <label>Task Title <span class="text-danger">*</span></label>
            <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="e.g. Design foundation layout" MaxLength="300" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle" ErrorMessage="Task title required." CssClass="invalid-feedback d-block" Display="Dynamic" />
        </div>

        <div class="form-group">
            <label>Description</label>
            <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4"
                placeholder="Detailed task description, acceptance criteria..." MaxLength="4000" />
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Project <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-control" OnSelectedIndexChanged="ddlProject_Changed" AutoPostBack="true">
                        <asp:ListItem Value="">— Select Project —</asp:ListItem>
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlProject" InitialValue="" ErrorMessage="Project required." CssClass="invalid-feedback d-block" Display="Dynamic" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Assign To</label>
                    <asp:DropDownList ID="ddlAssignee" runat="server" CssClass="form-control">
                        <asp:ListItem Value="">— Unassigned —</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-4">
                <div class="form-group">
                    <label>Priority <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Low">Low</asp:ListItem>
                        <asp:ListItem Value="Medium" Selected="True">Medium</asp:ListItem>
                        <asp:ListItem Value="High">High</asp:ListItem>
                        <asp:ListItem Value="Critical">Critical</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="col-md-4">
                <div class="form-group">
                    <label>Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control">
                        <asp:ListItem Value="ToDo" Selected="True">To Do</asp:ListItem>
                        <asp:ListItem Value="InProgress">In Progress</asp:ListItem>
                        <asp:ListItem Value="UnderReview">Under Review</asp:ListItem>
                        <asp:ListItem Value="Done">Done</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="col-md-4">
                <div class="form-group">
                    <label>Est. Hours</label>
                    <asp:TextBox ID="txtEstHours" runat="server" CssClass="form-control" placeholder="e.g. 8" MaxLength="6" />
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="form-group">
                    <label>Start Date</label>
                    <asp:TextBox ID="txtStart" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label>Due Date</label>
                    <asp:TextBox ID="txtDue" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
            </div>
        </div>

        <div class="d-flex justify-content-end" style="gap:10px;">
            <a href="<%=ResolveUrl("~/Tasks/TaskList.aspx")%>" class="btn btn-secondary">Cancel</a>
            <asp:Button ID="btnSave" runat="server" Text="Create Task" CssClass="btn btn-primary" OnClick="btnSave_Click" />
        </div>
    </div>
</div>
</div>

<div class="col-lg-4">
    <div class="app-card">
        <div class="app-card-header"><h5><i class="fas fa-info-circle mr-2"></i>Guidelines</h5></div>
        <div class="app-card-body">
            <ul class="fs-13" style="color:var(--text-mid);line-height:2.2;padding-left:18px;">
                <li>Select a project first to see available team members</li>
                <li>Use Critical priority for blockers</li>
                <li>Set due dates to keep the team on track</li>
                <li>Assign to one team member for accountability</li>
            </ul>
        </div>
    </div>
</div>
</div>

</asp:Content>
