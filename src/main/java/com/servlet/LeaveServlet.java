package com.servlet;

import com.util.DBUtil;
import com.entity.Employee;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;
import java.util.Calendar;

@WebServlet("/leave")
public class LeaveServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");
        HttpSession session = req.getSession();
        Employee emp = (Employee) session.getAttribute("emp");
        if (emp == null) {
            resp.sendRedirect("login.jsp");
            return;
        }
        req.getRequestDispatcher("leave.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");
        HttpSession session = req.getSession();
        Employee emp = (Employee) session.getAttribute("emp");
        if (emp == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        // 用emp_no（员工编号，比如emp001）
        String empNo = emp.getEmpNo().trim();
        String leaveReason = req.getParameter("leaveReason");
        if (leaveReason == null || leaveReason.trim().length() < 5) {
            req.setAttribute("errorMsg", "请假理由不少于5字！");
            req.getRequestDispatcher("leave.jsp").forward(req, resp);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConn();
            // 检查今日是否已操作（用emp_no）
            String checkSql = "SELECT * FROM attendance WHERE emp_no = ? AND att_date = CURDATE()";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, empNo);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                req.setAttribute("errorMsg", "今日已打卡/请假，无法重复操作！");
                req.getRequestDispatcher("leave.jsp").forward(req, resp);
                return;
            }

            // 插入请假记录（用emp_no）
            DBUtil.closePstmt(pstmt);
            String insertSql = "INSERT INTO attendance(emp_no, att_date, att_status, leave_reason) VALUES (?, CURDATE(), '请假', ?)";
            pstmt = conn.prepareStatement(insertSql);
            pstmt.setString(1, empNo);
            pstmt.setString(2, leaveReason.trim());
            if (pstmt.executeUpdate() > 0) {
                req.setAttribute("successMsg", "请假成功！");
            } else {
                req.setAttribute("errorMsg", "请假失败！");
            }
        } catch (SQLException e) {
            req.setAttribute("errorMsg", "提交失败：" + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.closeRs(rs);
            DBUtil.closePstmt(pstmt);
            DBUtil.closeConn(conn);
        }
        req.getRequestDispatcher("leave.jsp").forward(req, resp);
    }
}