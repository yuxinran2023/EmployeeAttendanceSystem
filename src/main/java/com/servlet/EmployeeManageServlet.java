package com.servlet;

import com.entity.Employee;
import com.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/employeeManage") // 映射路径与页面表单action一致
public class EmployeeManageServlet extends HttpServlet {

    // MD5加密工具方法：密码加密存储
    private String md5Encrypt(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] bytes = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) sb.append('0');
                sb.append(hex);
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("密码加密失败", e);
        }
    }

    // 修复后的doGet方法：处理查询/显示全部逻辑
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");
        String op = req.getParameter("op");
        String queryEmpName = req.getParameter("queryEmpName");

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Employee> employeeList = new ArrayList<>();

        try {
            conn = DBUtil.getConn();
            String sql;
            // 处理查询/显示全部逻辑
            if ("search".equals(op) && queryEmpName != null && !queryEmpName.trim().isEmpty()) {
                sql = "SELECT emp_id, emp_no, emp_name, password, is_admin, dept_name, account_type FROM employee WHERE emp_name LIKE ? ORDER BY emp_id DESC";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, "%" + queryEmpName.trim() + "%");
            } else {
                sql = "SELECT emp_id, emp_no, emp_name, password, is_admin, dept_name, account_type FROM employee ORDER BY emp_id DESC";
                pstmt = conn.prepareStatement(sql);
            }
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Employee emp = new Employee();
                emp.setEmpId(rs.getInt("emp_id"));
                emp.setEmpNo(rs.getString("emp_no"));
                emp.setEmpName(rs.getString("emp_name"));
                emp.setPassword(rs.getString("password"));
                emp.setIsAdmin(rs.getInt("is_admin"));
                emp.setDeptName(rs.getString("dept_name"));
                employeeList.add(emp);
            }
            req.setAttribute("employeeList", employeeList);
            req.setAttribute("queryEmpName", queryEmpName);
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "查询员工列表失败！");
        } finally {
            DBUtil.closeRs(rs);
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
        req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");
        String op = req.getParameter("op");

        // 增加op非空判断，避免空指针
        if (op == null) {
            req.setAttribute("errorMsg", "操作类型异常，请重试！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
            return;
        }

        if ("add".equals(op)) {
            handleAddEmployee(req, resp); // 处理添加员工
        } else if ("delete".equals(op)) {
            handleDeleteEmployee(req, resp); // 处理删除员工
        } else if ("edit".equals(op)) {
            handleEditEmployee(req, resp); // 处理修改员工
        } else {
            req.setAttribute("errorMsg", "未知操作类型，请重试！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
        }
    }

    // 处理添加员工（核心修改：补充account_type字段插入）
    private void handleAddEmployee(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String empNo = req.getParameter("empNo");
        String empName = req.getParameter("empName");
        String password = req.getParameter("password");
        String isAdminStr = req.getParameter("isAdmin");
        String deptName = req.getParameter("deptName");

        // 完善参数非空校验
        if (empNo == null || empNo.trim().isEmpty() || empName == null || empName.trim().isEmpty()
                || password == null || password.trim().isEmpty() || isAdminStr == null || deptName == null) {
            req.setAttribute("errorMsg", "请填写完整员工信息！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
            return;
        }

        int isAdmin;
        try {
            isAdmin = Integer.parseInt(isAdminStr);
            // 校验isAdmin只能是0或1
            if (isAdmin != 0 && isAdmin != 1) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "账号类型参数异常！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
            return;
        }

        // 根据isAdmin生成account_type（匹配数据库表字段）
        String accountType = isAdmin == 1 ? "管理员" : "普通员工";
        // 密码MD5加密
        String encryptedPwd = md5Encrypt(password);

        Connection conn = DBUtil.getConn();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            // 1. 先校验员工编号是否重复
            String checkSql = "SELECT * FROM employee WHERE emp_no=?";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, empNo);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                req.setAttribute("errorMsg", "员工编号已存在，无法重复添加！");
                req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
                return;
            }

            // 2. 编号不重复，执行添加（核心：补充account_type字段）
            DBUtil.closePstmt(pstmt); // 关闭之前的pstmt
            String insertSql = "INSERT INTO employee(emp_no, emp_name, password, account_type, is_admin, dept_name) VALUES (?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(insertSql);
            pstmt.setString(1, empNo);
            pstmt.setString(2, empName);
            pstmt.setString(3, encryptedPwd);
            pstmt.setString(4, accountType); // 插入account_type字段
            pstmt.setInt(5, isAdmin);
            pstmt.setString(6, deptName);
            pstmt.executeUpdate();

            req.setAttribute("addMsg", "员工添加成功！");
            // 重定向到员工管理页面，刷新列表
            resp.sendRedirect(req.getContextPath() + "/employeeManage");
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "添加失败：" + e.getMessage());
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
        } finally {
            DBUtil.closeRs(rs);
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
    }

    // 处理删除员工
    private void handleDeleteEmployee(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String empIdStr = req.getParameter("empId");
        if (empIdStr == null) {
            req.setAttribute("errorMsg", "员工ID参数缺失！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
            return;
        }

        int empId;
        try {
            empId = Integer.parseInt(empIdStr);
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "员工ID格式异常！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
            return;
        }

        Connection conn = DBUtil.getConn();
        PreparedStatement pstmt = null;
        try {
            String deleteSql = "DELETE FROM employee WHERE emp_id=?";
            pstmt = conn.prepareStatement(deleteSql);
            pstmt.setInt(1, empId);
            pstmt.executeUpdate();
            // 删除成功后重定向，避免表单重复提交
            resp.sendRedirect(req.getContextPath() + "/employeeManage");
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "删除失败，该员工可能有关联考勤记录！");
            req.getRequestDispatcher("/employeeManage.jsp").forward(req, resp);
        } finally {
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
    }

    // 处理修改员工（补充account_type字段更新，修复参数接收/校验逻辑）
    private void handleEditEmployee(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String empNo = req.getParameter("empNo");
        String empIdStr = req.getParameter("empId");
        String empName = req.getParameter("empName");
        String password = req.getParameter("password");
        String isAdminStr = req.getParameter("isAdmin");
        String deptName = req.getParameter("deptName");

        // 1. 严格的参数非空+格式校验
        if (empNo == null || empNo.trim().isEmpty()
                || empIdStr == null || empIdStr.trim().isEmpty()
                || empName == null || empName.trim().isEmpty()
                || password == null || password.trim().isEmpty()
                || isAdminStr == null || deptName == null) {
            req.setAttribute("errorMsg", "请填写完整修改信息！");
            req.getRequestDispatcher("/editEmployee.jsp").forward(req, resp);
            return;
        }

        int empId, isAdmin;
        try {
            empId = Integer.parseInt(empIdStr);
            isAdmin = Integer.parseInt(isAdminStr);
            // 校验isAdmin只能是0（普通员工）或1（管理员）
            if (isAdmin != 0 && isAdmin != 1) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "参数格式异常（员工ID/管理员标识必须是数字）！");
            req.getRequestDispatcher("/editEmployee.jsp").forward(req, resp);
            return;
        }

        // 2. 生成账号类型、加密密码
        String accountType = isAdmin == 1 ? "管理员" : "普通员工";
        String encryptedPwd = md5Encrypt(password);

        // 3. 执行数据库更新
        Connection conn = DBUtil.getConn();
        PreparedStatement pstmt = null;
        try {
            // 更新SQL：包含dept_name+account_type字段，确保部门信息同步
            String updateSql = "UPDATE employee SET emp_no=?, emp_name=?, password=?, account_type=?, is_admin=?, dept_name=? WHERE emp_id=?";
            pstmt = conn.prepareStatement(updateSql);
            pstmt.setString(1, empNo.trim());
            pstmt.setString(2, empName.trim());
            pstmt.setString(3, encryptedPwd);
            pstmt.setString(4, accountType);
            pstmt.setInt(5, isAdmin);
            pstmt.setString(6, deptName); // 同步修改部门名称
            pstmt.setInt(7, empId);

            // 执行更新并打印影响行数（调试用）
            int affectRows = pstmt.executeUpdate();
            System.out.println("修改员工影响行数：" + affectRows); // 控制台输出，验证是否更新成功

            // 4. 更新成功，重定向到员工列表页
            resp.sendRedirect(req.getContextPath() + "/employeeManage");
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "修改失败：" + e.getMessage());
            req.getRequestDispatcher("/editEmployee.jsp").forward(req, resp);
        } finally {
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
    }
}
