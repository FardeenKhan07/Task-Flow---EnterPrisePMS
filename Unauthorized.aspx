<%@ Page Language="C#" CodeFile="Unauthorized.aspx.cs" Inherits="Unauthorized" AutoEventWireup="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <title>Access Denied — Enterprise PM</title>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <style>
        body{font-family:'Inter',sans-serif;background:#F4F5F7;display:flex;align-items:center;justify-content:center;min-height:100vh;margin:0;}
        .box{background:#fff;border-radius:12px;padding:56px;text-align:center;max-width:440px;box-shadow:0 6px 24px rgba(9,30,66,.18);}
        .icon-wrap{width:80px;height:80px;background:#FFEBE6;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 24px;}
        h2{color:#172B4D;font-weight:700;margin-bottom:8px;}
        p{color:#42526E;font-size:14px;line-height:1.7;}
        a{display:inline-block;margin-top:24px;background:#0052CC;color:#fff;padding:12px 28px;border-radius:6px;text-decoration:none;font-weight:600;}
    </style>
</head>
<body>
<div class="box">
    <div class="icon-wrap"><i class="fas fa-ban" style="font-size:36px;color:#DE350B;"></i></div>
    <h2>Access Denied</h2>
    <p>You do not have permission to view this page.<br/>Please contact your administrator if you believe this is an error.</p>
    <a href="javascript:history.back()"><i class="fas fa-arrow-left mr-2"></i>Go Back</a>
</div>
</body>
</html>
