<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Timestamp" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page isELIgnored="false" %>
<html>
<head>
  <title>考勤统计</title>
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
      padding: 20px;
      background-color: #f5f7fa;
      min-height: calc(100vh - 46px);
    }
    .module-card {
      background-color: #f8fafc;
      border-radius: 10px;
      padding: 25px;
      margin-bottom: 30px;
      box-shadow: 0 3px 12px rgba(0,0,0,0.1);
    }
    .module-title {
      font-size: 18px;
      font-weight: 600;
      color: #03dbf8;
      margin-bottom: 20px;
      padding-bottom: 10px;
      border-bottom: 2px solid #e0f2fe;
    }
    .data-table {
      width: 100%;
      border-collapse: collapse;
      table-layout: fixed;
    }
    .data-table th, .data-table td {
      border: 1px solid #ddd;
      padding: 10px;
      text-align: center;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .data-table th {
      background-color: #f0f8ff;
    }
    .query-form {
      margin-bottom: 20px;
      padding: 15px;
      background-color: #f8fafc;
      border-radius: 8px;
      box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    }
    .query-form input[type="text"] {
      padding: 6px 10px;
      width: 200px;
      margin-right: 10px;
    }
    .query-form input[type="submit"] {
      padding: 6px 15px;
      cursor: pointer;
      background-color: #03dbf8;
      color: #fff;
      border: none;
      border-radius: 4px;
    }
    .empty-tip {
      color: #666;
      text-align: center;
      padding: 20px 0;
    }
    .error-tip {
      color: red;
      text-align: center;
      padding: 10px 0;
    }
    .table-scroll-container {
      max-height: 400px;
      overflow-y: auto;
      margin-top: 10px;
    }
  </style>
</head>
<body>
<%
  // 管理员权限验证
  Employee loginEmp = (Employee) session.getAttribute("emp");
  if (loginEmp == null || loginEmp.getIsAdmin() != 1) {
    response.sendRedirect(request.getContextPath() + "/index.jsp");
    return;
  }
  int isAdmin = loginEmp.getIsAdmin();
  String currentPage = "attendanceStat"; // 当前页面标识
  String queryEmpName = request.getParameter("queryEmpName");
%>

<!-- 顶部导航 -->
<div class="top-nav">
  <a href="${pageContext.request.contextPath}/index.jsp" class="<%= currentPage.equals("index") ? "active" : "" %>">返回首页</a>
  <a href="${pageContext.request.contextPath}/attendance" class="<%= currentPage.equals("attendance") ? "active" : "" %>">考勤打卡</a>
  <a href="${pageContext.request.contextPath}/leave" class="<%= currentPage.equals("leave") ? "active" : "" %>">请假申请</a>
  <a href="${pageContext.request.contextPath}/record.jsp" class="<%= currentPage.equals("record") ? "active" : "" %>">我的考勤记录</a>
  <a href="${pageContext.request.contextPath}/employeeManage" class="<%= currentPage.equals("employeeManage") ? "active" : "" %>">员工管理</a>
  <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="<%= currentPage.equals("attendanceStat") ? "active" : "" %>">考勤统计</a>
  <a href="${pageContext.request.contextPath}/logout" style="margin-left: auto;">退出登录</a>
</div>

<!-- 页面内容 -->
<div class="page-content">
  <h2 style="color: #03dbf8; margin-bottom: 20px; text-align: center;">员工考勤统计</h2>

  <!-- 单个员工查询表单 -->
  <div class="query-form">
    <form action="${pageContext.request.contextPath}/attendanceStat.jsp" method="get">
      <label for="queryEmpName">查询员工考勤明细：</label>
      <input type="text" id="queryEmpName" name="queryEmpName" placeholder="输入员工姓名" value="<%= queryEmpName == null ? "" : queryEmpName %>">
      <input type="submit" value="查询明细">
    </form>
  </div>

  <!-- 单个员工明细展示 -->
  <% if (queryEmpName != null && !queryEmpName.trim().isEmpty()) { %>
  <div class="module-card">
    <div class="module-title">「<%= queryEmpName %>」的考勤明细</div>
    <div class="table-scroll-container">
      <table class="data-table">
        <tr>
          <th>记录编号</th>
          <th>考勤日期</th>
          <th>考勤精准时间</th>
          <th>考勤状态</th>
          <th>请假理由</th>
        </tr>
        <%
          Connection empConn = null;
          PreparedStatement empPstmt = null;
          ResultSet empRs = null;
          ResultSet attRs = null;
          boolean empExists = false;
          try {
            empConn = DBUtil.getConn();
            String empSql = "SELECT emp_no, emp_name FROM employee WHERE emp_name = ?";
            empPstmt = empConn.prepareStatement(empSql);
            empPstmt.setString(1, queryEmpName.trim());
            empRs = empPstmt.executeQuery();
            if (empRs.next()) {
              empExists = true;
              String empNo = empRs.getString("emp_no");
              String realEmpName = empRs.getString("emp_name");
              String attSql = "SELECT att_id, att_date, att_datetime, att_status, leave_reason FROM attendance WHERE emp_no = ? ORDER BY att_date DESC, att_datetime DESC";
              empPstmt = empConn.prepareStatement(attSql);
              empPstmt.setString(1, empNo);
              attRs = empPstmt.executeQuery();
              if (!attRs.isBeforeFirst()) { %>
        <tr>
          <td colspan="5" class="empty-tip">「<%= realEmpName %>」暂无考勤记录！</td>
        </tr>
        <% } else {
          while (attRs.next()) {
            Timestamp attDatetime = attRs.getTimestamp("att_datetime"); %>
        <tr>
          <td><%= attRs.getInt("att_id") %></td>
          <td><%= attRs.getDate("att_date") %></td>
          <td>
            <% if (attDatetime != null) { %>
            <fmt:formatDate value="<%= attDatetime %>" pattern="yyyy-MM-dd HH:mm:ss" />
            <% } else { %>
            --
            <% } %>
          </td>
          <td><%= attRs.getString("att_status") %></td>
          <td><%= attRs.getString("leave_reason") == null ? "" : attRs.getString("leave_reason") %></td>
        </tr>
        <% }
        }
        } else { %>
        <tr>
          <td colspan="5" class="error-tip">未找到姓名为「<%= queryEmpName %>」的员工！</td>
        </tr>
        <% }
        } catch (SQLException e) {
          e.printStackTrace(); %>
        <tr>
          <td colspan="5" class="error-tip">查询失败：<%= e.getMessage() %></td>
        </tr>
        <% } finally {
          DBUtil.closeRs(empRs);
          DBUtil.closeRs(attRs);
          DBUtil.closePstmt(empPstmt);
          DBUtil.closeConn(empConn);
        } %>
      </table>
    </div>
  </div>
  <% } %>

  <!-- 所有员工汇总 -->
  <div class="module-card">
    <div class="module-title">所有员工考勤汇总</div>
    <table class="data-table">
      <tr>
        <th>员工ID</th>
        <th>员工编号</th>
        <th>员工姓名</th>
        <th>总考勤天数</th>
        <th>正常出勤</th>
        <th>请假天数</th>
      </tr>
      <%
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
          conn = DBUtil.getConn();
          String sql = "SELECT e.emp_id, e.emp_no, e.emp_name, " +
                  "COUNT(a.att_date) AS total_days, " +
                  "SUM(CASE WHEN a.att_status = '出勤' THEN 1 ELSE 0 END) AS normal_days, " +
                  "SUM(CASE WHEN a.att_status = '请假' THEN 1 ELSE 0 END) AS leave_days " +
                  "FROM employee e LEFT JOIN attendance a ON e.emp_no = a.emp_no " +
                  "GROUP BY e.emp_id, e.emp_no, e.emp_name ORDER BY e.emp_id DESC";
          pstmt = conn.prepareStatement(sql);
          rs = pstmt.executeQuery();
          boolean hasData = false;
          while (rs.next()) {
            hasData = true;
      %>
      <tr>
        <td><%= rs.getInt("emp_id") %></td>
        <td><%= rs.getString("emp_no") %></td>
        <td><%= rs.getString("emp_name") %></td>
        <td><%= rs.getInt("total_days") %></td>
        <td><%= rs.getInt("normal_days") %></td>
        <td><%= rs.getInt("leave_days") %></td>
      </tr>
      <%
        }
        if (!hasData) {
      %>
      <tr>
        <td colspan="6" class="empty-tip">暂无员工考勤数据！</td>
      </tr>
      <%
          }
        } catch (SQLException e) {
          e.printStackTrace();
          out.print("<tr><td colspan='6' class='error-tip'>统计查询失败：" + e.getMessage() + "</td></tr>");
        } finally {
          DBUtil.closeRs(rs);
          DBUtil.closePstmt(pstmt);
          DBUtil.closeConn(conn);
        }
      %>
    </table>
  </div>
</div>
</body>
</html>