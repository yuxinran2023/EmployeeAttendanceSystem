<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isELIgnored="false" %>
<style>
    .top-nav {
        background-color: #03dbf8;
        padding: 12px 20px;
        color: #fff;
        display: flex;
        align-items: center;
        box-shadow: 0 2px 8px rgba(0,0,0,0.2);
    }
    .top-nav-btn {
        color: #fff;
        text-decoration: none;
        padding: 6px 12px;
        border-radius: 4px;
        margin-right: 15px;
        background-color: rgba(255,255,255,0.1);
        font-size: 14px;
        transition: background-color 0.3s;
    }
    .top-nav-btn:hover {
        background-color: rgba(255,255,255,0.2);
    }
    .main-layout {
        display: flex;
        height: calc(100vh - 46px);
    }
    .left-nav {
        width: 200px;
        background-color: #03dbf8;
        padding-top: 30px;
        box-shadow: 2px 0 8px rgba(0,0,0,0.1);
    }
    .left-nav-link {
        display: block;
        color: #fff;
        text-decoration: none;
        padding: 12px 20px;
        font-size: 15px;
        transition: background-color 0.3s;
    }
    .left-nav-link:hover {
        background-color: rgba(255,255,255,0.1);
    }
    .left-nav-link.active {
        background-color: rgba(255,255,255,0.2);
        font-weight: bold;
    }
    .right-content {
        flex: 1;
        padding: 20px;
        overflow-y: auto;
        background-color: #f5f7fa;
    }
</style>

<div class="top-nav">
    <a href="${pageContext.request.contextPath}/index.jsp" class="top-nav-btn">返回首页</a>
    <a href="${pageContext.request.contextPath}/logout" class="top-nav-btn">退出登录</a>
</div>

<div class="main-layout">
    <div class="left-nav">
        <%-- 补充“我的考勤记录”的active样式，和其他导航项一致 --%>
        <a href="${pageContext.request.contextPath}/attendance" class="left-nav-link <%= request.getRequestURI().contains("attendance") ? "active" : "" %>">考勤打卡</a>
        <a href="${pageContext.request.contextPath}/leave" class="left-nav-link <%= request.getRequestURI().contains("leave") ? "active" : "" %>">请假申请</a>
        <a href="${pageContext.request.contextPath}/record.jsp" class="left-nav-link <%= request.getRequestURI().contains("record.jsp") ? "active" : "" %>">我的考勤记录</a>
        <a href="${pageContext.request.contextPath}/employeeManage" class="left-nav-link <%= request.getRequestURI().contains("employeeManage") ? "active" : "" %>">员工管理</a>
        <a href="${pageContext.request.contextPath}/attendanceStat.jsp" class="left-nav-link <%= request.getRequestURI().contains("attendanceStat.jsp") ? "active" : "" %>">考勤统计</a>
    </div>

    <div class="right-content">
        <%-- 其他页面引入后，在此处填充内容 --%>
    </div> <%-- 修正：把错误的</div- 改成正确的</div> --%>
</div> <%-- 闭合main-layout容器 --%>