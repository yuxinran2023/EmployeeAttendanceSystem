package com.dao;

import com.entity.AttendanceRecord;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AttendanceDAO {
    // 你的数据库配置（保留原有配置）
    private static final String DB_URL = "jdbc:mysql://localhost:3306/attendance_system ?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8";
    private static final String DB_USER = "root";
    private static final String DB_PWD = "123456";

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PWD);
    }

    private void closeResources(Connection conn, PreparedStatement pstmt, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 检查今日是否已操作（保留原有逻辑）
    public boolean checkAttendanceExists(String empNo) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            String sql = "SELECT COUNT(*) FROM attendance WHERE emp_no = ? AND att_date = CURDATE()";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, empNo);
            rs = pstmt.executeQuery();
            return rs.next() && rs.getInt(1) >= 1;
        } finally {
            closeResources(conn, pstmt, rs);
        }
    }

    // 打卡插入（新增：添加att_datetime字段，插入当前精准时间）
    public boolean insertAttendance(String empNo) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            // SQL新增att_datetime，值为当前系统精准时间
            String sql = "INSERT INTO attendance(emp_no, att_date, att_status, leave_reason, att_datetime) VALUES (?, CURDATE(), '出勤', '', CURRENT_TIMESTAMP)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, empNo);
            return pstmt.executeUpdate() > 0;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    // 查询员工考勤记录（新增：获取att_datetime字段）
    public List<AttendanceRecord> getEmployeeRecords(String empNo) throws SQLException {
        List<AttendanceRecord> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            // SQL新增查询att_datetime
            String sql = "SELECT * FROM attendance WHERE emp_no = ? ORDER BY att_date DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, empNo);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                AttendanceRecord r = new AttendanceRecord();
                r.setAttId(rs.getInt("att_id"));
                r.setEmpNo(rs.getString("emp_no"));
                r.setAttDate(rs.getDate("att_date"));
                r.setAttStatus(rs.getString("att_status"));
                r.setLeaveReason(rs.getString("leave_reason"));
                // 新增：设置精准时间
                r.setAttDatetime(rs.getTimestamp("att_datetime"));
                list.add(r);
            }
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return list;
    }
}