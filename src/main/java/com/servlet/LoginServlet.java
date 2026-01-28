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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    // MD5加密方法（和EmployeeManageServlet保持一致，用于密码加密对比）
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

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 解决中文姓名乱码问题
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");

        // 获取登录页面输入的员工姓名和密码
        String empName = req.getParameter("empName");
        String inputPassword = req.getParameter("password");

        // 声明数据库相关对象
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            // 1. 对输入的明文密码进行MD5加密
            String encryptedInputPwd = md5Encrypt(inputPassword);

            // 2. 获取数据库连接
            conn = DBUtil.getConn();

            // 3. 按员工姓名（emp_name）查询，匹配加密后的密码（核心：姓名登录+加密对比）
            String sql = "SELECT * FROM employee WHERE emp_name=? AND password=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, empName); // 传入员工姓名（如“系统管理员”）
            pstmt.setString(2, encryptedInputPwd); // 传入加密后的密码

            // 执行查询
            rs = pstmt.executeQuery();

            if (rs.next()) {
                // 登录成功：封装员工信息到Session，跳转到系统首页
                Employee emp = new Employee();
                emp.setEmpId(rs.getInt("emp_id"));
                emp.setEmpName(rs.getString("emp_name"));
                emp.setEmpNo(rs.getString("emp_no"));
                emp.setPassword(rs.getString("password"));
                emp.setIsAdmin(rs.getInt("is_admin"));
                emp.setDeptName(rs.getString("dept_name"));
                emp.setAccountType(rs.getString("account_type"));

                // 存储员工信息到Session，用于后续权限验证
                req.getSession().setAttribute("emp", emp);

                // 重定向到首页
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
            } else {
                // 登录失败：提示错误信息，转发回登录页
                req.setAttribute("errorMsg", "员工姓名或密码错误，请重新输入！");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // 数据库异常提示
            req.setAttribute("errorMsg", "登录异常，请联系管理员重试！");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } finally {
            // 关闭数据库资源，避免内存泄漏
            DBUtil.closeRs(rs);
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 访问/login路径时，直接跳转到登录页面
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }
}