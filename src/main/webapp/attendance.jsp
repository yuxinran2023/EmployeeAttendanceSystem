<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<html>
<head>
    <title>考勤打卡</title>
    <style>
        /* 顶部导航样式 */
        .top-nav {
            background-color: #03dbf8;
            padding: 12px 20px;
            color: #fff;
            display: flex;
            align-items: center;
            gap: 15px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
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
        .top-nav a.active {
            background-color: rgba(255,255,255,0.2);
            font-weight: bold;
        }
        /* 页面内容样式 */
        .page-content {
            padding: 30px;
            background-color: #f5f7fa;
            min-height: calc(100vh - 46px);
            text-align: center;
        }
        .clock-card {
            width: 400px;
            margin: 0 auto;
            padding: 25px;
            background-color: #fff;
            border-radius: 10px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.1);
        }
        .clock-btn {
            padding: 10px 30px;
            font-size: 16px;
            background-color: #03dbf8;
            color: #fff;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            margin-top: 20px;
        }
        .clock-btn:hover {
            background-color: #02bdd8;
        }
        .tip-text {
            color: #666;
            margin-top: 15px;
            font-size: 14px;
        }
        .success-msg {
            color: #4CAF50;
            margin-top: 20px;
        }
        .error-msg {
            color: #f44336;
            margin-top: 20px;
        }
    </style>
</head>
<body>
<%
    // 登录验证
    Employee loginEmp = (Employee) session.getAttribute("emp");
    if (loginEmp == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    int isAdmin = loginEmp.getIsAdmin();
    String currentPage = "attendance"; // 当前页面标识

    // 打卡逻辑（示例）
    String clockMsg = "";
    if (request.getParameter("op") != null && request.getParameter("op").equals("clock")) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConn();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            String today = sdf.format(new Date());
            // 检查今日是否已打卡
            String checkSql = "SELECT * FROM attendance WHERE emp_no=? AND att_date=?";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, loginEmp.getEmpNo());
            pstmt.setString(2, today);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                clockMsg = "<p class='error-msg'>今日已打卡，无需重复打卡！</p>";
            } else {
                // 插入打卡记录
                String insertSql = "INSERT INTO attendance(emp_no, att_date, att_datetime, att_status) VALUES (?, ?, ?, '出勤')";
                pstmt = conn.prepareStatement(insertSql);
                pstmt.setString(1, loginEmp.getEmpNo());
                pstmt.setString(2, today);
                pstmt.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
                pstmt.executeUpdate();
                clockMsg = "<p class='success-msg'>打卡成功！当前时间：" + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()) + "</p>";
            }
            DBUtil.closeRs(rs);
        } catch (SQLException e) {
            e.printStackTrace();
            clockMsg = "<p class='error-msg'>打卡失败：" + e.getMessage() + "</p>";
        } finally {
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
    }
%>

<!-- 顶部导航 -->
<div class="top-nav">
    <a href="${pageContext.request.contextPath}/index.jsp" class="<%= currentPage.equals("index") ? "active" : "" %>">返回首页</a>
    <a href="${pageContext.request.contextPath}/attendance" class="<%= currentPage.equals("attendance") ? "active" : "" %>">考勤打卡</a>
    <a href="${pageContext.request.contextPath}/leave" class="<%= currentPage.equals("leave") ? "active" : "" %>">请假申请</a>
    <a href="${pageContext.request.contextPath}/record.jsp" class="<%= currentPage.equals("record") ? "active" : "" %>">我的考勤记录</a>
    <% if (isAdmin == 1) { %>
    <a href="${pageContext.request.contextPath}/employeeManage" class="<%= currentPage.equals("employeeManage") ? "active" : "" %>">员工管理</a>
    <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="<%= currentPage.equals("attendanceStat") ? "active" : "" %>">考勤统计</a>
    <% } %>
    <a href="${pageContext.request.contextPath}/logout" style="margin-left: auto;">退出登录</a>
</div>

<!-- 页面内容 -->
<div class="page-content">
    <div class="clock-card">
        <h2>员工考勤打卡</h2>
        <p>当前登录：<%= loginEmp.getEmpName() %>（<%= loginEmp.getEmpNo() %>）</p>
        <p class="tip-text">今日日期：<%= new SimpleDateFormat("yyyy-MM-dd").format(new Date()) %></p>
        <form action="${pageContext.request.contextPath}/attendance" method="post">
            <input type="hidden" name="op" value="clock">
            <button type="submit" class="clock-btn">点击打卡</button>
        </form>
        <%= clockMsg %>
    </div>
</div>
</body>
</html>