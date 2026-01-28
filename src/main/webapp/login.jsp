<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>员工考勤管理系统 - 登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <style>
        /* 登录页（baby蓝清新风格） */
        .login-container {
            width: 100%;
            height: 100vh;
            background-color: #87CEFA; /* baby蓝背景 */
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-card {
            width: 100%;
            max-width: 420px;
            background-color: #fff;
            border-radius: 12px;
            padding: 40px 30px;
            box-shadow: 0 8px 24px rgba(0,0,0,0.15);
        }
        .login-logo {
            text-align: center;
            margin-bottom: 30px;
        }
        .login-logo h1 {
            color: #87CEFA;
            font-size: 26px;
            font-weight: bold;
        }
        .login-form .form-group {
            margin-bottom: 20px;
        }
        .login-form .form-label {
            display: block;
            text-align: left;
            margin-bottom: 8px;
            color: #666;
            font-size: 15px;
        }
        .login-form .form-input {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 15px;
        }
        .login-btn {
            width: 100%;
            padding: 12px;
            font-size: 16px;
            background-color: #87CEFA;
            color: #fff;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            transition: background-color 0.3s;
        }
        .login-btn:hover {
            background-color: #73b9f0;
        }
        .error-msg {
            color: #f5222d;
            text-align: center;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
<div class="login-container">
    <div class="login-card">
        <div class="login-logo">
            <h1>员工考勤管理系统</h1>
        </div>
        <form class="login-form" action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label class="form-label">员工姓名：</label>
                <!-- 无默认值admin001，仅保留占位提示 -->
                <input type="text" name="empName" class="form-input" required placeholder="请输入姓名">
            </div>
            <div class="form-group">
                <label class="form-label">登录密码：</label>
                <input type="password" name="password" class="form-input" required placeholder="请输入密码">
            </div>
            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="error-msg"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <div class="form-group">
                <button type="submit" class="login-btn">登录系统</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>