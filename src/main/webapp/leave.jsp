<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<html>
<head>
    <title>请假申请</title>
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
        }
        .leave-form {
            width: 450px;
            margin: 0 auto;
            padding: 25px;
            background-color: #fff;
            border-radius: 10px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.1);
        }
        .form-row {
            margin-bottom: 18px;
        }
        .form-row label {
            display: inline-block;
            width: 100px;
            text-align: right;
            margin-right: 10px;
            color: #666;
        }
        .form-row input, .form-row textarea, .form-row select {
            padding: 6px;
            width: 250px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .submit-btn {
            padding: 8px 25px;
            background-color: #03dbf8;
            color: #fff;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            margin-left: 110px;
            margin-top: 10px;
        }
        .submit-btn:hover {
            background-color: #02bdd8;
        }
        .success-msg {
            color: #4CAF50;
            text-align: center;
            margin-top: 20px;
        }
        .error-msg {
            color: #f44336;
            text-align: center;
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
    String currentPage = "leave"; // 当前页面标识

    // 请假申请逻辑
    String leaveMsg = "";
    if (request.getParameter("op") != null && request.getParameter("op").equals("apply")) {
        String leaveDate = request.getParameter("leaveDate");
        String leaveReason = request.getParameter("leaveReason");
        if (leaveDate == null || leaveDate.trim().isEmpty() || leaveReason == null || leaveReason.trim().isEmpty()) {
            leaveMsg = "<p class='error-msg'>请假日期和理由不能为空！</p>";
        } else {
            Connection conn = null;
            PreparedStatement pstmt = null;
            try {
                conn = DBUtil.getConn();
                // 插入请假记录
                String insertSql = "INSERT INTO attendance(emp_no, att_date, att_datetime, att_status, leave_reason) VALUES (?, ?, ?, '请假', ?)";
                pstmt = conn.prepareStatement(insertSql);
                pstmt.setString(1, loginEmp.getEmpNo());
                pstmt.setString(2, leaveDate);
                pstmt.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
                pstmt.setString(4, leaveReason);
                pstmt.executeUpdate();
                leaveMsg = "<p class='success-msg'>请假申请提交成功！</p>";
            } catch (SQLException e) {
                e.printStackTrace();
                leaveMsg = "<p class='error-msg'>申请失败：" + e.getMessage() + "</p>";
            } finally {
                DBUtil.closePstmt(pstmt);
                DBUtil.closeConn(conn);
            }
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
    <div class="leave-form">
        <h2 style="text-align: center; color: #03dbf8; margin-bottom: 20px;">请假申请</h2>
        <form action="${pageContext.request.contextPath}/leave" method="post">
            <input type="hidden" name="op" value="apply">
            <div class="form-row">
                <label>请假日期：</label>
                <input type="date" name="leaveDate" required>
            </div>
            <div class="form-row">
                <label>请假理由：</label>
                <textarea name="leaveReason" rows="4" placeholder="请输入请假理由" required></textarea>
            </div>
            <button type="submit" class="submit-btn">提交申请</button>
        </form>
        <%= leaveMsg %>
    </div>
</div>
</body>
</html>