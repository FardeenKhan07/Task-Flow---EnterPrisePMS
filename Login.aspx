<%@ Page Language="C#" CodeFile="Login.aspx.cs" Inherits="Login" AutoEventWireup="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Login — Enterprise Project Management System</title>
    <meta name="description" content="Login to Enterprise Project Management System" />

    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.6.1/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" />
    <link rel="stylesheet" href="Content/app-styles.css" />
</head>
<body style="margin:0;padding:0;">

<form id="frmLogin" runat="server">

<div class="login-page">

    <!-- ── Left Branding Panel ───────────────────────────────── -->
    <div class="login-left">
        <canvas id="particleCanvas"></canvas>
        <div class="login-brand">
            <div class="brand-icon">
                <i class="fas fa-layer-group"></i>
            </div>
            <h2>Project Sphere</h2>
            <p>A comprehensive multi-department project management platform for large-scale industrial operations.</p>
        </div>

        <div class="login-features">
            <div class="login-feature">
                <i class="fas fa-sitemap"></i>
                <span>Multi-Department Support — Civil, IT, Electrical &amp; more</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-tasks"></i>
                <span>Full project &amp; task lifecycle management</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-chart-line"></i>
                <span>Real-time dashboards &amp; progress reports</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-users"></i>
                <span>3-tier role hierarchy — Unit Head, Manager, Employee</span>
            </div>
            <div class="login-feature">
                <i class="fas fa-shield-alt"></i>
                <span>Secure audit trail &amp; activity logging</span>
            </div>
        </div>
    </div>

    <!-- ── Right Login Form ──────────────────────────────────── -->
    <div class="login-right">

        <div class="login-form-header">
            <h3>Welcome back 👋</h3>
            <p>Sign in to your account to continue</p>
        </div>

        <!-- Error / Info messages -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-banner alert-danger fade-in-up mb-4">
            <i class="fas fa-exclamation-circle"></i>
            <asp:Literal ID="litError" runat="server"></asp:Literal>
        </asp:Panel>

        <asp:Panel ID="pnlInfo" runat="server" Visible="false" CssClass="alert-banner alert-info fade-in-up mb-4">
            <i class="fas fa-info-circle"></i>
            <asp:Literal ID="litInfo" runat="server"></asp:Literal>
        </asp:Panel>

        <!-- Username -->
        <div class="form-group">
            <label for="txtUsername">Username</label>
            <div class="input-group">
                <div class="input-group-prepend">
                    <span class="input-group-text" style="background:#fff;border-right:none;">
                        <i class="fas fa-user" style="color:var(--text-light);"></i>
                    </span>
                </div>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control"
                    AutoCompleteType="Disabled" style="border-left:none;" MaxLength="50" />
            </div>
            <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                ControlToValidate="txtUsername"
                ErrorMessage="Username is required."
                CssClass="invalid-feedback d-block"
                Display="Dynamic" />
        </div>

        <!-- Password -->
        <div class="form-group">
            <label for="txtPassword">Password</label>
            <div class="input-group">
                <div class="input-group-prepend">
                    <span class="input-group-text" style="background:#fff;border-right:none;">
                        <i class="fas fa-lock" style="color:var(--text-light);"></i>
                    </span>
                </div>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control"
                    TextMode="Password" style="border-left:none;border-right:none;" MaxLength="100" />
                <div class="input-group-append">
                    <button type="button" class="input-group-text" id="togglePwd"
                            style="background:#fff;cursor:pointer;border-left:none;"
                            onclick="togglePassword()">
                        <i class="fas fa-eye" id="eyeIcon" style="color:var(--text-light);"></i>
                    </button>
                </div>
            </div>
            <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                ControlToValidate="txtPassword"
                ErrorMessage="Password is required."
                CssClass="invalid-feedback d-block"
                Display="Dynamic" />
        </div>

        <!-- Remember Me + Forgot Password row -->
        <div class="d-flex align-items-center justify-content-between mb-4">
            <div class="custom-control custom-checkbox">
                <asp:CheckBox ID="chkRemember" runat="server" CssClass="custom-control-input" ClientIDMode="Static" />
                <label class="custom-control-label" for="chkRemember" style="font-size:13px;color:var(--text-mid);">
                    Remember me
                </label>
            </div>
            <a href="ForgotPassword.aspx" style="font-size:13px;color:var(--primary);font-weight:500;">
                Forgot password?
            </a>
        </div>

        <!-- Submit Button -->
        <asp:Button ID="btnLogin" runat="server" Text="Sign In"
            CssClass="btn btn-primary btn-lg w-100"
            OnClick="btnLogin_Click"
            UseSubmitBehavior="true">
        </asp:Button>



        <p class="text-center mt-4" style="font-size:12px;color:var(--text-light);">
            &copy; <%=DateTime.Now.Year %> Enterprise Project Management System. All rights reserved.
        </p>

    </div><!-- /login-right -->

</div><!-- /login-page -->

</form>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    // ── Particle Canvas Animation ──────────────────────────────
    (function() {
        var canvas = document.getElementById('particleCanvas');
        if (!canvas) return;
        var ctx = canvas.getContext('2d');
        var particles = [];
        function resize() { canvas.width = canvas.offsetWidth; canvas.height = canvas.offsetHeight; }
        window.addEventListener('resize', resize);
        resize();
        for (var i = 0; i < 65; i++) {
            particles.push({
                x: Math.random() * canvas.width,
                y: Math.random() * canvas.height,
                r: Math.random() * 2.5 + 0.8,
                dx: (Math.random() - 0.5) * 0.45,
                dy: (Math.random() - 0.5) * 0.45,
                op: Math.random() * 0.45 + 0.1
            });
        }
        function draw() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            particles.forEach(function(p) {
                ctx.beginPath();
                ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
                ctx.fillStyle = 'rgba(255,255,255,' + p.op + ')';
                ctx.fill();
                p.x += p.dx; p.y += p.dy;
                if (p.x < 0 || p.x > canvas.width)  p.dx = -p.dx;
                if (p.y < 0 || p.y > canvas.height) p.dy = -p.dy;
            });
            for (var i = 0; i < particles.length; i++) {
                for (var j = i + 1; j < particles.length; j++) {
                    var d = Math.hypot(particles[i].x - particles[j].x, particles[i].y - particles[j].y);
                    if (d < 115) {
                        ctx.beginPath();
                        ctx.moveTo(particles[i].x, particles[i].y);
                        ctx.lineTo(particles[j].x, particles[j].y);
                        ctx.strokeStyle = 'rgba(255,255,255,' + (0.12 * (1 - d / 115)) + ')';
                        ctx.lineWidth = 0.6;
                        ctx.stroke();
                    }
                }
            }
            requestAnimationFrame(draw);
        }
        draw();
    })();

    // ── Password toggle ───────────────────────────────────────
    function togglePassword() {
        var pwd = document.getElementById('<%= txtPassword.ClientID %>');
        var icon = document.getElementById('eyeIcon');
        if (pwd.type === 'password') { pwd.type = 'text'; icon.className = 'fas fa-eye-slash'; }
        else { pwd.type = 'password'; icon.className = 'fas fa-eye'; }
    }

</script>
</body>
</html>
