package com.servlet;

import com.dao.AttendanceDAO;
import com.entity.AttendanceRecord;
import com.entity.Employee;
import com.util.DBUtil;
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
import java.util.List;

@WebServlet("/record")
public class RecordServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("utf-8");
        resp.setContentType("text/html;charset=utf-8");
        HttpSession session = req.getSession();
        Employee emp = (Employee) session.getAttribute("emp");

        // 补充：重新查询员工信息，确保获取dept_name
        if (emp != null) {
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            try {
                conn = DBUtil.getConn();
                // 新增：查询时包含dept_name字段
                String sql = "SELECT emp_id, emp_no, emp_name, dept_name FROM employee WHERE emp_no = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, emp.getEmpNo());
                rs = pstmt.executeQuery();
                if (rs.next()) {
                    emp.setDeptName(rs.getString("dept_name")); // 设置部门名称
                    session.setAttribute("emp", emp); // 重新存入session
                }
            } catch (SQLException e) {
                e.printStackTrace();
            } finally {
                DBUtil.closeRs(rs);
                DBUtil.closePstmt(pstmt);
                DBUtil.closeConn(conn);
            }
        }

        if (emp == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        // 查询考勤记录（原有逻辑保留）
        AttendanceDAO dao = new AttendanceDAO();
        try {
            List<AttendanceRecord> list = dao.getEmployeeRecords(emp.getEmpNo());
            req.setAttribute("myAttendanceList", list);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        req.getRequestDispatcher("record.jsp").forward(req, resp);
    }
}