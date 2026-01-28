<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isELIgnored="false" %> <%-- 强制开启EL解析，关键修正 --%>
<%@ page import="com.entity.Employee" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.SQLException" %>
<html>
<head>
    <title>修改员工信息</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/global.css">
    <style>
        /* ========== 蓝色顶部导航样式（和请假申请页一致） ========== */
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
        .top-nav a.active { /* 员工管理导航项高亮 */
            background-color: rgba(255,255,255,0.2);
            font-weight: bold;
        }
        .top-nav a.logout {
            margin-left: auto; /* 退出登录靠右显示 */
        }

        /* ========== 页面内容布局（移除左侧导航后适配） ========== */
        .page-content {
            padding: 30px;
            background-color: #f5f7fa;
            min-height: calc(100vh - 46px);
        }
        .right-content {
            max-width: 800px;
            margin: 0 auto;
        }

        /* 修改员工专属样式（保留你原有所有样式） */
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
        }
        .btn-group {
            margin-top: 20px;
            text-align: center;
        }
        .btn-group .btn {
            margin: 0 8px;
        }
        .error-msg {
            color: #ff4444;
            text-align: center;
            margin-top: 10px;
            font-size: 14px;
        }
    </style>
</head>
<body>
<%
    Employee loginEmp = (Employee) session.getAttribute("emp");
    if (loginEmp == null || loginEmp.getIsAdmin() != 1) {
        // 关键修正：脚本片段中用Java API获取上下文路径
        String contextPath = request.getContextPath();
        response.sendRedirect(contextPath + "/index.jsp");
        return;
    }
    // 当前页面标识（用于员工管理导航项高亮）
    String currentPage = "employeeManage";
    int isAdmin = loginEmp.getIsAdmin();

    String empIdStr = request.getParameter("empId");
    if (empIdStr == null) {
        String contextPath = request.getContextPath();
        response.sendRedirect(contextPath + "/employeeManage");
        return;
    }
    int empId = Integer.parseInt(empIdStr);
    // 查询要修改的员工信息
    String empNo = "";
    String empName = "";
    String password = "";
    int empIsAdmin = 0; // 避免变量名冲突，改为empIsAdmin
    String deptName = "";
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConn();
        String sql = "SELECT emp_no, emp_name, password, is_admin, dept_name FROM employee WHERE emp_id=?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, empId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            empNo = rs.getString("emp_no");
            empName = rs.getString("emp_name");
            password = rs.getString("password");
            empIsAdmin = rs.getInt("is_admin");
            deptName = rs.getString("dept_name") == null ? "未分配" : rs.getString("dept_name");
        } else {
            String contextPath = request.getContextPath();
            response.sendRedirect(contextPath + "/employeeManage");
            return;
        }
    } catch (SQLException e) {
        e.printStackTrace();
        String contextPath = request.getContextPath();
        response.sendRedirect(contextPath + "/employeeManage");
        return;
    } finally {
        DBUtil.closeRs(rs);
        DBUtil.closePstmt(pstmt);
        DBUtil.closeConn(conn);
    }
%>

<!-- ========== 替换后的蓝色顶部导航（和请假申请页一致，移除左侧导航） ========== -->
<div class="top-nav">
    <a href="${pageContext.request.contextPath}/index.jsp" class="<%= currentPage.equals("index") ? "active" : "" %>">返回首页</a>
    <a href="${pageContext.request.contextPath}/attendance" class="<%= currentPage.equals("attendance") ? "active" : "" %>">考勤打卡</a>
    <a href="${pageContext.request.contextPath}/leave" class="<%= currentPage.equals("leave") ? "active" : "" %>">请假申请</a>
    <a href="${pageContext.request.contextPath}/record" class="<%= currentPage.equals("record") ? "active" : "" %>">我的考勤记录</a>
    <a href="${pageContext.request.contextPath}/employeeManage" class="<%= currentPage.equals("employeeManage") ? "active" : "" %>">员工管理</a>
    <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="<%= currentPage.equals("attendanceStat") ? "active" : "" %>">考勤统计</a>
    <a href="${pageContext.request.contextPath}/logout" class="logout">退出登录</a>
</div>

<!-- ========== 页面内容区域（保留你原有表单逻辑，移除左侧导航和main-layout） ========== -->
<div class="page-content">
    <div class="right-content">
        <h2 class="page-title">修改员工信息</h2>

        <div class="module-card">
            <div class="module-title">员工信息修改</div>
            <form action="${pageContext.request.contextPath}/employeeManage" method="post" onsubmit="return checkEditForm()">
                <input type="hidden" name="op" value="edit">
                <input type="hidden" name="empId" value="<%= empId %>">
                <div class="form-row">
                    <label>员工编号：</label>
                    <input type="text" name="empNo" class="form-input" required value="<%= empNo %>">
                </div>
                <div class="form-row">
                    <label>员工姓名：</label>
                    <input type="text" name="empName" class="form-input" required value="<%= empName %>">
                </div>
                <div class="form-row">
                    <label>登录密码：</label>
                    <input type="password" name="password" class="form-input" required value="<%= password %>">
                </div>
                <div class="form-row">
                    <label>所属部门：</label>
                    <select name="deptName" class="form-input" required>
                        <option value="技术部" <%= deptName.equals("技术部") ? "selected" : "" %>>技术部</option>
                        <option value="人事部" <%= deptName.equals("人事部") ? "selected" : "" %>>人事部</option>
                        <option value="财务部" <%= deptName.equals("财务部") ? "selected" : "" %>>财务部</option>
                        <option value="市场部" <%= deptName.equals("市场部") ? "selected" : "" %>>市场部</option>
                        <option value="行政部" <%= deptName.equals("行政部") ? "selected" : "" %>>行政部</option>
                        <option value="未分配" <%= deptName.equals("未分配") ? "selected" : "" %>>未分配</option>
                    </select>
                </div>
                <div class="form-row">
                    <label>是否管理员：</label>
                    <div style="flex: 1;">
                        <input type="radio" name="isAdmin" value="0" <%= empIsAdmin == 0 ? "checked" : "" %>> 普通员工
                        <input type="radio" name="isAdmin" value="1" <%= empIsAdmin == 1 ? "checked" : "" %> style="margin-left: 20px;"> 管理员
                    </div>
                </div>
                <div class="btn-group">
                    <button type="submit" class="btn btn-primary">保存修改</button>
                    <a href="${pageContext.request.contextPath}/employeeManage" class="btn btn-default">取消返回</a>
                </div>
                <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="error-msg" style="margin-top: 15px;"><%= request.getAttribute("errorMsg") %></div>
                <% } %>
            </form>
        </div>
    </div>
</div>

<script>
    // 修正后的表单校验脚本：空字符串判断无空格、trim去首尾空格
    function checkEditForm() {
        var empNo = document.getElementsByName("empNo")[0].value.trim();
        var empName = document.getElementsByName("empName")[0].value.trim();
        var password = document.getElementsByName("password")[0].value.trim();

        if (empNo === "") {
            alert("员工编号不能为空！");
            return false;
        }
        if (empName === "") {
            alert("员工姓名不能为空！");
            return false;
        }
        if (password === "") {
            alert("登录密码不能为空！");
            return false;
        }
        return true;
    }
</script>
</body>
</html>