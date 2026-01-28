<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page isELIgnored="false" %>
<html>
<head>
    <title>员工考勤管理系统 - 首页</title>
    <!-- 引入全局样式表（保留原有） -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <style>
        /* ========== 顶部导航栏（和请假申请页完全一致） ========== */
        .top-nav {
            background-color: #03dbf8;
            padding: 12px 20px;
            color: #fff;
            display: flex;
            align-items: center;
            gap: 15px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
            margin: 0;
        }
        .top-nav a {
            color: #fff;
            text-decoration: none;
            padding: 6px 12px;
            border-radius: 4px;
            font-size: 14px;
            transition: background-color 0.3s;
        }
        .top-nav a:hover {
            background-color: rgba(255,255,255,0.2);
        }
        .top-nav a.active { /* 首页的“返回首页”高亮 */
            background-color: rgba(255,255,255,0.2);
            font-weight: bold;
        }
        .top-nav a.logout {
            margin-left: auto; /* 退出登录靠右 */
        }

        /* ========== 首页内容样式（适配无左侧导航） ========== */
        .page-content {
            padding: 30px;
            background-color: #f5f7fa;
            min-height: calc(100vh - 46px);
        }
        .welcome-box {
            margin-bottom: 30px;
        }
        .welcome-box h2 {
            margin: 0 0 10px 0;
            color: #333;
            text-align: center;
        }
        .welcome-box .info {
            color: #666;
            font-size: 14px;
            text-align: center;
        }
        /* 功能卡片（保留原有样式，适配全屏） */
        .card-group {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 25px;
            max-width: 1000px;
            margin: 0 auto;
        }
        .home-card {
            text-align: center;
            padding: 35px 20px;
            cursor: pointer;
            border-radius: 10px;
            background-color: #f0f8ff;
            border: 1px solid #2E5EAA;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        .home-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 10px 20px rgba(46, 94, 170, 0.2);
            background-color: #fff;
        }
        .card-text {
            font-size: 18px;
            color: #333;
            font-weight: 600;
        }
    </style>
</head>
<body>
<%
    // 登录验证
    Employee emp = (Employee) session.getAttribute("emp");
    if (emp == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    int isAdmin = emp.getIsAdmin();
    String currentPage = "index"; // 首页标识，用于导航高亮
%>

<!-- ========== 顶部导航栏（替换原有左侧导航） ========== -->
<div class="top-nav">
    <!-- 首页：“返回首页”即当前页，设置active高亮 -->
    <a href="${pageContext.request.contextPath}/index.jsp" class="<%= currentPage.equals("index") ? "active" : "" %>">返回首页</a>

    <!-- 通用功能项 -->
    <a href="${pageContext.request.contextPath}/attendance" class="<%= currentPage.equals("attendance") ? "active" : "" %>">考勤打卡</a>
    <a href="${pageContext.request.contextPath}/leave" class="<%= currentPage.equals("leave") ? "active" : "" %>">请假申请</a>
    <a href="${pageContext.request.contextPath}/record" class="<%= currentPage.equals("record") ? "active" : "" %>">我的考勤记录</a>

    <!-- 管理员专属功能项 -->
    <% if (isAdmin == 1) { %>
    <a href="${pageContext.request.contextPath}/employeeManage" class="<%= currentPage.equals("employeeManage") ? "active" : "" %>">员工管理</a>
    <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="<%= currentPage.equals("attendanceStat") ? "active" : "" %>">考勤统计</a>
    <% } %>

    <!-- 退出登录（靠右显示） -->
    <a href="${pageContext.request.contextPath}/logout" class="logout">退出登录</a>
</div>

<!-- ========== 首页内容区域（无左侧导航，全屏显示） ========== -->
<div class="page-content">
    <div class="welcome-box">
        <h2>欢迎登录，<%= emp.getEmpName() %>！</h2>
        <div class="info">
            账号类型：<%= isAdmin == 1 ? "管理员" : "普通员工" %> |
            所属部门：<%= emp.getDeptName() == null ? "未分配" : emp.getDeptName() %>
        </div>
    </div>

    <!-- 功能卡片组（保留原有交互） -->
    <div class="card-group">
        <a href="${pageContext.request.contextPath}/attendance" style="text-decoration: none;">
            <div class="home-card">
                <div class="card-text">考勤打卡</div>
            </div>
        </a>
        <a href="${pageContext.request.contextPath}/leave" style="text-decoration: none;">
            <div class="home-card">
                <div class="card-text">请假申请</div>
            </div>
        </a>
        <a href="${pageContext.request.contextPath}/record" style="text-decoration: none;">
            <div class="home-card">
                <div class="card-text">我的考勤记录</div>
            </div>
        </a>
        <% if (isAdmin == 1) { %>
        <a href="${pageContext.request.contextPath}/employeeManage" style="text-decoration: none;">
            <div class="home-card">
                <div class="card-text">员工管理</div>
            </div>
        </a>
        <a href="${pageContext.request.contextPath}/attendanceStat.jsp" style="text-decoration: none;">
            <div class="home-card">
                <div class="card-text">考勤统计</div>
            </div>
        </a>
        <% } %>
    </div>
</div>
</body>
</html>