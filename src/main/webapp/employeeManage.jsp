<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page isELIgnored="false" %>
<html>
<head>
    <title>员工管理（仅管理员可见）</title>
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
            box-shadow: 0 3px 12px rgba(135,206,250,0.1);
        }
        .module-title {
            font-size: 18px;
            font-weight: 600;
            color: #03dbf8;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0f2fe;
        }
        .form-row {
            display: flex;
            align-items: center;
            margin-bottom: 18px;
            gap: 10px;
        }
        .form-row label {
            width: 120px;
            text-align: right;
            color: #666;
            font-size: 14px;
        }
        .form-row .form-input {
            flex: 1;
            max-width: 300px;
            padding: 6px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .btn-group {
            margin-top: 10px;
            text-align: center;
        }
        .btn {
            padding: 6px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            margin: 0 8px;
        }
        .btn-primary {
            background-color: #03dbf8;
            color: #fff;
        }
        .btn-danger {
            background-color: #f44336;
            color: #fff;
            padding: 4px 8px;
            font-size: 12px;
        }
        .page-title {
            color: #03dbf8;
            margin-bottom: 20px;
            text-align: center;
        }
        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }
        .data-table th, .data-table td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: center;
        }
        .data-table th {
            background-color: #f0f8ff;
        }
        .success-msg {
            color: #4CAF50;
            text-align: center;
            margin-top: 15px;
        }
        .error-msg {
            color: #f44336;
            text-align: center;
            margin-top: 15px;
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
    String currentPage = "employeeManage"; // 当前页面标识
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
    <h2 class="page-title">员工管理（仅管理员可见）</h2>

    <!-- 员工信息查询 -->
    <div class="module-card">
        <div class="module-title">员工信息查询</div>
        <form action="${pageContext.request.contextPath}/employeeManage" method="get">
            <input type="hidden" name="op" value="search">
            <div class="form-row">
                <label>员工姓名：</label>
                <input type="text" name="queryEmpName" class="form-input" placeholder="输入员工姓名" value="<%= queryEmpName == null ? "" : queryEmpName %>">
            </div>
            <div class="btn-group">
                <button type="submit" class="btn btn-primary">查询员工</button>
                <button type="button" class="btn btn-default" onclick="window.location.href='${pageContext.request.contextPath}/employeeManage?op=showAll'">显示全部</button>
            </div>
        </form>
    </div>

    <!-- 添加新员工 -->
    <div class="module-card">
        <div class="module-title">添加新员工</div>
        <form action="${pageContext.request.contextPath}/employeeManage" method="post" onsubmit="return checkAddForm()">
            <input type="hidden" name="op" value="add">
            <div class="form-row">
                <label>员工编号：</label>
                <input type="text" name="empNo" class="form-input" required placeholder="不可重复">
            </div>
            <div class="form-row">
                <label>员工姓名：</label>
                <input type="text" name="empName" class="form-input" required placeholder="输入姓名">
            </div>
            <div class="form-row">
                <label>登录密码：</label>
                <input type="password" name="password" class="form-input" required placeholder="默认123456">
            </div>
            <div class="form-row">
                <label>所属部门：</label>
                <select name="deptName" class="form-input" required>
                    <option value="技术部">技术部</option>
                    <option value="人事部">人事部</option>
                    <option value="财务部">财务部</option>
                    <option value="市场部">市场部</option>
                    <option value="行政部">行政部</option>
                    <option value="未分配" selected>未分配</option>
                </select>
            </div>
            <div class="form-row">
                <label>是否管理员：</label>
                <div style="flex: 1;">
                    <input type="radio" name="isAdmin" value="0" checked> 普通员工
                    <input type="radio" name="isAdmin" value="1" style="margin-left: 20px;"> 管理员
                </div>
            </div>
            <div class="btn-group">
                <button type="submit" class="btn btn-primary">添加员工</button>
            </div>
            <% if (request.getAttribute("addMsg") != null) { %>
            <div class="success-msg"><%= request.getAttribute("addMsg") %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="error-msg"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
        </form>
    </div>

    <!-- 员工列表 -->
    <div class="module-card">
        <div class="module-title">员工列表</div>
        <table class="data-table">
            <tr>
                <th>员工ID</th>
                <th>员工编号</th>
                <th>员工姓名</th>
                <th>所属部门</th>
                <th>账号类型</th>
                <th>操作</th>
            </tr>
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                try {
                    conn = DBUtil.getConn();
                    String sql;
                    if (queryEmpName != null && !queryEmpName.trim().isEmpty()) {
                        sql = "SELECT emp_id, emp_no, emp_name, dept_name, is_admin FROM employee WHERE emp_name LIKE ? ORDER BY emp_id DESC";
                        pstmt = conn.prepareStatement(sql);
                        pstmt.setString(1, "%" + queryEmpName.trim() + "%");
                    } else {
                        sql = "SELECT emp_id, emp_no, emp_name, dept_name, is_admin FROM employee ORDER BY emp_id DESC";
                        pstmt = conn.prepareStatement(sql);
                    }
                    rs = pstmt.executeQuery();
                    boolean hasEmp = false;
                    while (rs.next()) {
                        hasEmp = true;
                        int empId = rs.getInt("emp_id");
                        String empNo = rs.getString("emp_no");
                        String empName = rs.getString("emp_name");
                        String deptName = rs.getString("dept_name");
                        int isAdminEmp = rs.getInt("is_admin");
                        String adminText = isAdminEmp == 1 ? "管理员" : "普通员工";
            %>
            <tr>
                <td><%= empId %></td>
                <td><%= empNo %></td>
                <td><%= empName %></td>
                <td><%= deptName == null ? "未分配" : deptName %></td>
                <td><%= adminText %></td>
                <td>
                    <form action="${pageContext.request.contextPath}/employeeManage" method="post" style="margin: 0; display: inline-block;">
                        <input type="hidden" name="op" value="delete">
                        <input type="hidden" name="empId" value="<%= empId %>">
                        <button type="submit" class="btn btn-danger" onclick="return confirm('确定删除？')">删除</button>
                    </form>
                    <a href="${pageContext.request.contextPath}/editEmployee.jsp?empId=<%= empId %>" class="btn btn-primary" style="padding: 4px 8px; font-size: 12px; text-decoration: none;">修改</a>
                </td>
            </tr>
            <%
                }
                if (!hasEmp) {
            %>
            <tr>
                <td colspan="6" style="color: #666;">暂无员工信息，请先添加！</td>
            </tr>
            <%
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    out.print("<tr><td colspan='6' class='error-msg'>查询员工列表失败！</td></tr>");
                } finally {
                    if (rs != null) DBUtil.closeRs(rs);
                    if (pstmt != null) DBUtil.closePstmt(pstmt);
                    if (conn != null) DBUtil.closeConn(conn);
                }
            %>
        </table>
    </div>
</div>

<script>
    function checkAddForm() {
        var empNo = document.getElementsByName("empNo")[0].value;
        var empName = document.getElementsByName("empName")[0].value;
        if (empNo.trim() === "") {
            alert("员工编号不能为空！");
            return false;
        }
        if (empName.trim() === "") {
            alert("员工姓名不能为空！");
            return false;
        }
        return true;
    }
</script>
</body>
</html>