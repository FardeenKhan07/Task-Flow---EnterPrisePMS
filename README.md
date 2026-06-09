# Enterprise Project Management System
## ASP.NET Web Forms + SQL Server | Visual Studio 2017

> A full-scale, Jira/Azure DevOps-style project management system for multi-department industrial enterprises.

---

## 🚀 Quick Start

### 1. Database Setup
1. Open **SQL Server Management Studio (SSMS)**
2. Connect to your SQL Server instance
3. Open and execute `Database/CreateDatabase.sql`
   - Creates the `EnterpriseProjectMS` database
   - All 14 tables with indexes
   - Seed data: 1 Unit Head, 5 Managers, 10 Employees, sample projects & tasks

### 2. Configure Connection String
Edit `Web.config` → find `<connectionStrings>`:
```xml
<connectionStrings>
  <add name="EntPMSConn"
       connectionString="Server=YOUR_SERVER;Database=EnterpriseProjectMS;Integrated Security=True;"
       providerName="System.Data.SqlClient" />
</connectionStrings>
```
Replace `YOUR_SERVER` with your SQL Server instance name (e.g., `localhost`, `.\SQLEXPRESS`).

### 3. Open in Visual Studio 2017
1. File → Open → Website (or open the `.sln` if generated)
2. Select folder `EnterpriseProjectMS/`
3. Build → Press F5 to run

---

## 🔑 Default Login Credentials

| Role | Username | Password |
|------|----------|----------|
| Unit Head | `unithead` | `Admin@123` |
| IT Manager | `mgr_it` | `Admin@123` |
| Civil Manager | `mgr_civil` | `Admin@123` |
| IT Employee | `ivan_it` | `Admin@123` |
| Civil Employee | `eve_civil` | `Admin@123` |

> ⚠️ All users are forced to change password on first login.

---

## 📁 Project Structure

```
EnterpriseProjectMS/
│
├── App_Code/               # C# utility classes
│   ├── DBHelper.cs         # ADO.NET database wrapper
│   ├── SessionHelper.cs    # Session management + RBAC
│   ├── ActivityLogger.cs   # Audit trail logging
│   ├── EmailHelper.cs      # SMTP + HTML email templates
│   ├── FileHelper.cs       # File upload/download/delete
│   ├── NotificationHelper.cs  # In-app notifications
│   ├── UserDAL.cs          # User data access layer
│   ├── ProjectDAL.cs       # Project data access layer
│   ├── TaskDAL.cs          # Task data access layer
│   ├── DepartmentDAL.cs    # Department data access layer
│   └── ReportDAL.cs        # Reports & analytics queries
│
├── Includes/               # Master page
│   ├── MasterPage.master
│   └── MasterPage.master.cs
│
├── Content/
│   └── app-styles.css      # Complete CSS design system
│
├── Admin/                  # Unit Head pages
│   ├── Dashboard.aspx      # Enterprise-wide dashboard
│   ├── Users.aspx          # User management
│   ├── UserForm.aspx       # Add/Edit user
│   ├── Departments.aspx    # Department management
│   ├── EmailSettings.aspx  # SMTP configuration
│   └── ActivityLog.aspx    # Audit log viewer
│
├── Manager/
│   └── Dashboard.aspx      # Department manager dashboard
│
├── Employee/
│   └── Dashboard.aspx      # Employee task dashboard
│
├── Projects/
│   ├── ProjectList.aspx    # All projects (table + card view)
│   ├── ProjectDetails.aspx # Project details + Gantt + files
│   └── ProjectForm.aspx    # Create/edit project
│
├── Tasks/
│   ├── TaskBoard.aspx      # Kanban board (drag & drop)
│   ├── TaskList.aspx       # Tabular task list
│   ├── TaskDetails.aspx    # Task details + comments + files
│   └── TaskForm.aspx       # Create/edit task
│
├── Reports/
│   └── Reports.aspx        # 4-tab report page + CSV export
│
├── Handlers/               # ASHX HTTP handlers
│   ├── TaskStatusHandler.ashx   # Kanban drag-drop AJAX
│   ├── NotifHandler.ashx        # Notification AJAX
│   └── FileDownload.ashx        # Secure file download
│
├── Uploads/                # Auto-created at runtime
│   ├── Tasks/
│   └── Projects/
│
├── Database/
│   └── CreateDatabase.sql  # Full schema + seed data
│
├── Login.aspx              # Split-screen login
├── Logout.aspx             # Session clear + redirect
├── ChangePassword.aspx     # Password change page
├── Unauthorized.aspx       # 403 access denied
└── Web.config              # Application configuration
```

---

## ✨ Features

### Role-Based Access Control
| Feature | Unit Head | Manager | Employee |
|---------|-----------|---------|----------|
| All departments overview | ✅ | ❌ | ❌ |
| User management | ✅ | ❌ | ❌ |
| Department management | ✅ | ❌ | ❌ |
| Create projects | ✅ | ✅ (own dept) | ❌ |
| Create/assign tasks | ✅ | ✅ | ❌ |
| Update task status | ✅ | ✅ | ✅ (own tasks) |
| View reports | ✅ | ✅ (own dept) | ❌ |
| Activity log | ✅ | ✅ | ❌ |

### Modules
- **Dashboards** — Role-specific with Chart.js visualizations
- **Kanban Board** — Drag-and-drop with SortableJS + AJAX updates
- **Project Management** — Dual table/card view, status tracking
- **Gantt Chart** — dhtmlxGantt timeline per project
- **Task Management** — Comments, attachments, progress tracking
- **Reports** — 4-tab analytics with CSV export
- **Notifications** — In-app (real-time polling) + email (SMTP)
- **File Management** — Upload/download/delete (10MB limit)
- **Audit Log** — Every action tracked with user, IP, timestamp
- **Email Settings** — SMTP configuration (Gmail, Outlook, etc.)

---

## 🛠 Technology Stack

| Layer | Technology |
|-------|-----------|
| Backend | ASP.NET Web Forms 4.x, C# |
| Database | SQL Server (SSMS 2017+) |
| UI Framework | Bootstrap 4.6 |
| Charts | Chart.js 3.9 |
| Gantt | dhtmlxGantt (CDN) |
| Drag-Drop | SortableJS 1.15 |
| DataTables | DataTables 1.13 |
| Icons | Font Awesome 6 |
| Fonts | Google Fonts — Inter |
| Notifications | Toastr.js |

---

## ⚙️ Optional: Email Notifications

1. Login as Unit Head → Admin → Email Settings
2. Enter your SMTP credentials:
   - **Gmail**: Server `smtp.gmail.com`, Port `587`, SSL On
   - Use a Gmail **App Password** (requires 2FA enabled)
3. Click **Send Test Email** to verify

---

## 📊 Database Schema (Key Tables)

- `tblUsers` — All users with role and department
- `tblRoles` — UnitHead, Manager, Employee
- `tblDepartments` — Civil, Mechanical, Electrical, Safety, IT, Admin
- `tblProjects` — Projects with status, priority, budget, Gantt dates
- `tblTasks` — Tasks with assignment, comments, attachments
- `tblTaskComments` — Comment thread per task
- `tblTaskAttachments` — Files attached to tasks
- `tblProjectAttachments` — Files attached to projects
- `tblNotifications` — In-app notification store
- `tblActivityLog` — Full audit trail
- `tblEmailSettings` — SMTP configuration

---

## 🎓 College Major Project Notes

This project demonstrates:
- ✅ 3-tier architecture (Presentation, Business Logic, Data Access)
- ✅ Role-based security with Forms Authentication
- ✅ Complete CRUD operations across all entities
- ✅ Real-world patterns: DAL, Helper classes, HTTP Handlers
- ✅ AJAX interactions (Kanban drag-drop, notifications polling)
- ✅ Audit trail and security (SHA-256 hashing, RBAC)
- ✅ File upload/download with validation
- ✅ Email integration (SMTP)
- ✅ Modern responsive UI (Bootstrap 4 + custom CSS)
- ✅ Data visualization (Chart.js, Gantt chart)
- ✅ CSV report export

---

*Built with ❤️ — Enterprise Project Management System v1.0*
