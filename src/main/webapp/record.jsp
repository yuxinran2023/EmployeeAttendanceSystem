<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Timestamp" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>我的考勤记录</title>
    <style>
        /* ========== 顶部导航核心样式 ========== */
        .top-nav {
            background-color: #03dbf8;
            padding: 12px 20px;
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: flex-start; /* 导航项左对齐 */
            gap: 15px; /* 导航项之间的间距 */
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
        .top-nav a.active { /* 当前页面导航项高亮 */
            background-color: rgba(255,255,255,0.2);
            font-weight: bold;
        }

        /* ========== 页面内容样式 ========== */
        .page-content {
            padding: 20px;
            background-color: #f5f7fa;
            min-height: calc(100vh - 46px); /* 填满顶部导航下方的空间 */
        }
        h2 {
            text-align: center;
            color: #333;
            margin: 0 0 20px 0;
        }
        .table-wrap {
            width: 100%;
            max-width: 1200px; /* 内容居中，限制最大宽度 */
            margin: 0 auto;
            overflow: hidden;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 10px;
            text-align: center;
        }
        th {
            background-color: #f0f8ff;
        }
        .table-scroll {
            max-height: 500px;
            overflow-y: auto;
        }
        .empty-tip {
            color: #666;
            text-align: center;
            padding: 30px 0;
        }
    </style>
</head>
<body>
<%
    // 1. 登录验证
    Employee loginEmp = (Employee) session.getAttribute("emp");
    if (loginEmp == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    // 2. 获取用户身份（0=普通员工，1=管理员）
    int isAdmin = loginEmp.getIsAdmin();
    // 3. 当前页面标识（用于导航项高亮）
    String currentPage = "record";
%>

<!-- ========== 顶部导航（核心：动态渲染） ========== -->
<div class="top-nav">
    <!-- 通用项：返回首页 -->
    <a href="${pageContext.request.contextPath}/index.jsp" class="<%= currentPage.equals("index") ? "active" : "" %>">返回首页</a>

    <!-- 通用项：考勤打卡 -->
    <a href="${pageContext.request.contextPath}/attendance" class="<%= currentPage.equals("attendance") ? "active" : "" %>">考勤打卡</a>

    <!-- 通用项：请假申请 -->
    <a href="${pageContext.request.contextPath}/leave" class="<%= currentPage.equals("leave") ? "active" : "" %>">请假申请</a>

    <!-- 通用项：我的考勤记录 -->
    <a href="${pageContext.request.contextPath}/record.jsp" class="<%= currentPage.equals("record") ? "active" : "" %>">我的考勤记录</a>

    <!-- 管理员专属项：员工管理 -->
    <% if (isAdmin == 1) { %>
    <a href="${pageContext.request.contextPath}/employeeManage" class="<%= currentPage.equals("employeeManage") ? "active" : "" %>">员工管理</a>
    <% } %>

    <!-- 管理员专属项：考勤统计 -->
    <% if (isAdmin == 1) { %>
    <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="<%= currentPage.equals("attendanceStat") ? "active" : "" %>">考勤统计</a>
    <% } %>

    <!-- 通用项：退出登录（放最后） -->
    <a href="${pageContext.request.contextPath}/logout" style="margin-left: auto;">退出登录</a>
</div>

<!-- ========== 页面核心内容 ========== -->
<div class="page-content">
    <h2>我的考勤记录</h2>
    <div class="table-wrap">
        <div class="table-scroll">
            <table>
                <thead>
                <tr>
                    <th>记录编号</th>
                    <th>考勤日期</th>
                    <th>考勤精准时间</th>
                    <th>考勤状态</th>
                    <th>请假理由</th>
                </tr>
                </thead>
                <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;
                    try {
                        conn = DBUtil.getConn();
                        String sql = "SELECT att_id, att_date, att_datetime, att_status, leave_reason " +
                                "FROM attendance WHERE emp_no = ? ORDER BY att_date DESC, att_datetime DESC";
                        pstmt = conn.prepareStatement(sql);
                        pstmt.setString(1, loginEmp.getEmpNo());
                        rs = pstmt.executeQuery();

                        if (!rs.isBeforeFirst()) {
                %>
                <tr>
                    <td colspan="5" class="empty-tip">暂无考勤记录</td>
                </tr>
                <%
                } else {
                    while (rs.next()) {
                        Timestamp attDatetime = rs.getTimestamp("att_datetime");
                %>
                <tr>
                    <td><%= rs.getInt("att_id") %></td>
                    <td><%= rs.getDate("att_date") %></td>
                    <td>
                        <% if (attDatetime != null) { %>
                        <fmt:formatDate value="<%= attDatetime %>" pattern="yyyy-MM-dd HH:mm:ss" />
                        <% } else { %>
                        --
                        <% } %>
                    </td>
                    <td><%= rs.getString("att_status") %></td>
                    <td><%= rs.getString("leave_reason") == null ? "" : rs.getString("leave_reason") %></td>
                </tr>
                <%
                        }
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                %>
                <tr>
                    <td colspan="5" style="color: red; text-align: center; padding: 20px;">查询失败：<%= e.getMessage() %></td>
                </tr>
                <%
                    } finally {
                        if (rs != null) DBUtil.closeRs(rs);
                        if (pstmt != null) DBUtil.closePstmt(pstmt);
                        if (conn != null) DBUtil.closeConn(conn);
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>