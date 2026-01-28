package com.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DBUtil {
    // 1. 核心修正：添加allowPublicKeyRetrieval=true解决认证问题
    // 补充characterEncoding=utf8确保中文不乱码（可选但推荐）
    private static final String URL = "jdbc:mysql://localhost:3306/attendance_system?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true&characterEncoding=utf8";
    private static final String USER = "root";
    private static final String PASSWORD = "123456";

    // 静态代码块：加载MySQL驱动
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("MySQL驱动加载成功！");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            // 抛出运行时异常，强制终止程序（驱动加载失败无法运行）
            throw new RuntimeException("MySQL驱动加载失败！请检查是否导入mysql-connector-java依赖", e);
        }
    }

    // 获取数据库连接（修正：连接失败抛出异常，避免返回null）
    public static Connection getConn() {
        try {
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("数据库连接成功！");
            return conn;
        } catch (SQLException e) {
            e.printStackTrace();
            // 抛出运行时异常，让上层感知连接失败（如LoginServlet能捕获并提示）
            throw new RuntimeException("数据库连接失败！请检查：1.URL/账号/密码 2.MySQL服务是否启动 3.allowPublicKeyRetrieval参数", e);
        }
    }

    // 关闭结果集ResultSet
    public static void closeRs(ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 关闭预处理语句PreparedStatement
    public static void closePstmt(PreparedStatement pstmt) {
        if (pstmt != null) {
            try {
                pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 关闭数据库连接Connection
    public static void closeConn(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("数据库连接已关闭！");
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 统一关闭所有资源的便捷方法
    public static void closeAll(ResultSet rs, PreparedStatement pstmt, Connection conn) {
        closeRs(rs);
        closePstmt(pstmt);
        closeConn(conn);
    }
}