<%@ Page Language="C#" CodeFile="TaskDetails.aspx.cs" Inherits="Tasks_TaskDetails"
    MasterPageFile="~/Includes/MasterPage.master" AutoEventWireup="true" %>

<asp:Content ID="cTitle" ContentPlaceHolderID="TitleContent" runat="server">
    <asp:Literal ID="litTitle" runat="server">Task</asp:Literal> — Enterprise PM
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

<!-- Top Info -->
<div class="page-header mb-3">
    <div style="flex:1;">
        <div class="d-flex align-items-center gap-2 mb-1">
            <span class='badge-priority priority-<asp:Literal ID="litPriorityClass" runat="server"></asp:Literal>'>
                <asp:Literal ID="litPriority" runat="server"></asp:Literal>
            </span>
            <span class='badge-status status-<asp:Literal ID="litStatusClass" runat="server"></asp:Literal>'>
                <asp:Literal ID="litStatus" runat="server"></asp:Literal>
            </span>
            <%--Overdue badge--%>
            <asp:Panel ID="pnlOverdue" runat="server" Visible="false">
                <span class="badge-status status-overdue"><i class="fas fa-fire"></i> Overdue</span>
            </asp:Panel>
        </div>
        <h2 style="margin-bottom:4px;"><asp:Literal ID="litTaskTitle" runat="server">Task</asp:Literal></h2>
        <div class="fs-13 text-muted d-flex" style="gap:16px;">
            <span><i class="fas fa-folder mr-1"></i>
                <a href='<%=ResolveUrl("~/Projects/ProjectDetails.aspx")%>?id=<asp:Literal ID="litProjectID" runat="server"></asp:Literal>'>
                    <asp:Literal ID="litProjectName" runat="server"></asp:Literal>
                </a>
            </span>
            <span><i class="fas fa-building mr-1"></i><asp:Literal ID="litDeptName" runat="server"></asp:Literal></span>
        </div>
    </div>
    <div class="d-flex" style="gap:8px;">
        <asp:Panel ID="pnlEditBtn" runat="server">
            <a href='#' id="editLink" runat="server" class="btn btn-secondary btn-sm">
                <i class="fas fa-edit"></i> Edit
            </a>
        </asp:Panel>
        <a href="<%=ResolveUrl("~/Tasks/TaskList.aspx")%>" class="btn btn-secondary btn-sm"><i class="fas fa-arrow-left"></i> Back</a>
    </div>
</div>

<div class="row">

    <!-- ── Left column: main content ────────────────────── -->
    <div class="col-lg-8">

        <!-- Description -->
        <div class="app-card mb-4">
            <div class="app-card-header"><h5><i class="fas fa-align-left mr-2"></i>Description</h5></div>
            <div class="app-card-body">
                <p style="color:var(--text-mid);line-height:1.8;">
                    <asp:Literal ID="litDesc" runat="server">No description provided.</asp:Literal>
                </p>
            </div>
        </div>

        <!-- Status Update (Employee — limited) -->
        <asp:Panel ID="pnlStatusUpdate" runat="server" CssClass="app-card mb-4">
            <div class="app-card-body py-3">
                <div class="d-flex align-items-center" style="gap:12px;">
                    <span class="fw-600 fs-13">Update Status:</span>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control" style="width:160px;"></asp:DropDownList>
                    <asp:TextBox ID="txtPct" runat="server" CssClass="form-control" TextMode="Number"
                        placeholder="%" style="width:80px;" />
                    <label class="fs-12 text-muted mb-0">% done</label>
                    <asp:Button ID="btnUpdateStatus" runat="server" Text="Update" CssClass="btn btn-primary btn-sm" OnClick="btnUpdateStatus_Click" CausesValidation="false" />
                </div>
            </div>
        </asp:Panel>

        <!-- Comments -->
        <div class="app-card mb-4">
            <div class="app-card-header">
                <h5><i class="fas fa-comments mr-2"></i>Comments (<asp:Literal ID="litCommentCount" runat="server">0</asp:Literal>)</h5>
            </div>
            <div class="app-card-body">
                <div id="commentsList">
                    <asp:Repeater ID="rptComments" runat="server" OnItemCommand="rptComments_ItemCommand">
                        <ItemTemplate>
                            <div class="comment-item">
                                <div class="comment-avatar"><%#GetInitials(Eval("FullName").ToString())%></div>
                                <div class="comment-body">
                                    <div>
                                        <span class="comment-author"><%#Eval("FullName")%></span>
                                        <span class="comment-time"><%#FormatTime(Eval("CreatedAt"))%></span>
                                    </div>
                                    <div class="comment-text"><%#System.Web.HttpUtility.HtmlEncode(Eval("CommentText").ToString())%></div>
                                    <asp:Panel runat="server" Visible='<%# Convert.ToInt32(Eval("UserID")) == SessionHelper.UserID %>' CssClass="mt-1">
                                        <asp:LinkButton runat="server" CssClass="btn btn-xs btn-secondary"
                                            CommandName="DelComment" CommandArgument='<%#Eval("CommentID")%>'
                                            OnClientClick="return confirm('Delete this comment?');">
                                            <i class="fas fa-trash"></i> Delete
                                        </asp:LinkButton>
                                    </asp:Panel>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <asp:Panel ID="pnlNoComments" runat="server" Visible="false" style="padding:20px 0;text-align:center;color:var(--text-light);font-size:13px;">
                    <i class="fas fa-comment-slash mr-1"></i>No comments yet. Be the first!
                </asp:Panel>

                <!-- Add Comment -->
                <div class="comment-box mt-3">
                    <div class="comment-avatar" style="background:var(--primary);"><%=GetMyInitials()%></div>
                    <div style="flex:1;">
                        <asp:TextBox ID="txtComment" runat="server" CssClass="form-control" TextMode="MultiLine"
                            Rows="2" placeholder="Add a comment..." MaxLength="2000" />
                        <asp:Button ID="btnComment" runat="server" Text="Post Comment"
                            CssClass="btn btn-primary btn-sm mt-2" OnClick="btnComment_Click" CausesValidation="false" />
                    </div>
                </div>
            </div>
        </div>

        <!-- Attachments -->
        <div class="app-card">
            <div class="app-card-header">
                <h5><i class="fas fa-paperclip mr-2"></i>Attachments (<asp:Literal ID="litAttachCount" runat="server">0</asp:Literal>)</h5>
                <button type="button" class="btn btn-sm btn-secondary" data-toggle="modal" data-target="#attachModal">
                    <i class="fas fa-upload"></i> Upload
                </button>
            </div>
            <div class="app-card-body">
                <asp:Repeater ID="rptAttach" runat="server" OnItemCommand="rptAttach_ItemCommand">
                    <HeaderTemplate><div class="row"></HeaderTemplate>
                    <ItemTemplate>
                        <div class="col-md-6 mb-3">
                            <div class="d-flex p-2" style="background:var(--bg-light);border-radius:var(--radius-md);border:1px solid var(--border);">
                                <i class='<%#FileHelper.GetFileIcon(Eval("FileName").ToString())%> fa-lg mr-2 mt-1'></i>
                                <div style="flex:1;min-width:0;">
                                    <div class="fw-600 fs-12 text-truncate"><%#Eval("FileName")%></div>
                                    <div class="fs-12 text-muted"><%#FileHelper.FormatFileSize(Convert.ToInt64(Eval("FileSize")))%></div>
                                </div>
                                <div class="d-flex" style="gap:4px;">
                                    <a href='<%=ResolveUrl("~/Handlers/FileDownload.ashx")%>?aid=<%#Eval("AttachmentID")%>&type=task' class="btn btn-xs btn-secondary">
                                        <i class="fas fa-download"></i>
                                    </a>
                                    <asp:LinkButton runat="server" CssClass="btn btn-xs btn-danger"
                                        CommandName="DelAttach" CommandArgument='<%#Eval("AttachmentID").ToString() + "|" + Eval("FilePath")%>'
                                        OnClientClick="return confirm('Delete this file?');">
                                        <i class="fas fa-trash"></i>
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoAttach" runat="server" Visible="false" style="text-align:center;padding:20px 0;color:var(--text-light);font-size:13px;">
                    <i class="fas fa-paperclip mr-1"></i>No attachments yet.
                </asp:Panel>
            </div>
        </div>

    </div><!-- /col-lg-8 -->

    <!-- ── Right sidebar: task meta ─────────────────────── -->
    <div class="col-lg-4">
        <div class="app-card mb-4">
            <div class="app-card-header"><h5><i class="fas fa-info-circle mr-2"></i>Details</h5></div>
            <div class="app-card-body">
                <table style="width:100%;font-size:13px;">
                    <tr>
                        <td class="text-muted py-2" style="width:40%;">Assignee</td>
                        <td class="fw-600 py-2">
                            <div class="d-flex align-items-center gap-1">
                                <div class="user-avatar" style="width:22px;height:22px;font-size:9px;"><asp:Literal ID="litAssigneeInitials" runat="server">?</asp:Literal></div>
                                <asp:Literal ID="litAssignee" runat="server">Unassigned</asp:Literal>
                            </div>
                        </td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Assigned By</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litAssignedBy" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Start Date</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litStartDate" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Due Date</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litDueDate" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Est. Hours</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litEstHours" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Actual Hours</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litActualHours" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Created</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litCreated" runat="server">—</asp:Literal></td>
                    </tr>
                    <tr>
                        <td class="text-muted py-2">Updated</td>
                        <td class="fw-600 py-2"><asp:Literal ID="litUpdated" runat="server">—</asp:Literal></td>
                    </tr>
                </table>

                <div class="mt-3">
                    <div class="d-flex justify-content-between fs-12 text-muted mb-1">
                        <span>Progress</span>
                        <span><asp:Literal ID="litPct" runat="server">0</asp:Literal>%</span>
                    </div>
                    <div class="progress progress-lg">
                        <div class="progress-bar bg-primary" id="taskProgress" runat="server" style="width:0%"></div>
                    </div>
                </div>
            </div>
        </div>
    </div><!-- /col-lg-4 -->

</div><!-- /row -->

<!-- Upload Modal -->
<div class="modal fade" id="attachModal" tabindex="-1">
    <div class="modal-dialog"><div class="modal-content">
        <div class="modal-header"><h5 class="modal-title">Upload File</h5>
            <button type="button" class="close" data-dismiss="modal"><span>&times;</span></button></div>
        <div class="modal-body">
            <asp:FileUpload ID="fuAttach" runat="server" CssClass="form-control-file" />
            <small class="text-muted d-block mt-2">Max 10MB. Allowed: PDF, DOC, XLS, PNG, JPG, ZIP…</small>
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
            <asp:Button ID="btnUpload" runat="server" Text="Upload" CssClass="btn btn-primary" OnClick="btnUpload_Click" CausesValidation="false" />
        </div>
    </div></div>
</div>

</asp:Content>
