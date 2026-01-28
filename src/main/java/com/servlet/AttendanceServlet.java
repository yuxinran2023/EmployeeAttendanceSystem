package com.servlet;

import com.dao.AttendanceDAO;
import com.entity.Employee;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/attendance")
public class AttendanceServlet extends HttpServlet {
    private AttendanceDAO dao = new AttendanceDAO();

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
        req.getRequestDispatcher("attendance.jsp").forward(req, resp);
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

        try {
            String empNo = emp.getEmpNo().trim();
            // 检查今日是否已操作
            if (dao.checkAttendanceExists(empNo)) {
                req.setAttribute("msg", "今日已打卡/请假，无法重复操作！");
                req.getRequestDispatcher("attendance.jsp").forward(req, resp);
                return;
            }
            // 调用insertAttendance（已自动插入精准时间）
            if (dao.insertAttendance(empNo)) {
                req.setAttribute("msg", "打卡成功！");
            } else {
                req.setAttribute("msg", "打卡失败！");
            }
        } catch (Exception e) {
            req.setAttribute("msg", "打卡失败原因：" + e.getMessage());
            e.printStackTrace();
        }
        req.getRequestDispatcher("attendance.jsp").forward(req, resp);
    }
}