package com.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class TestDBConnection {
    public static void main(String[] args) {
        // 替换成步骤2的配置
        String DB_URL = "jdbc:mysql://localhost:3306/employee_attendance?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8";
        String DB_USER = "root";
        String DB_PWD = "123456";

        try {
            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PWD);
            System.out.println("数据库连接成功！");
            conn.close();
        } catch (Exception e) {
            System.out.println("连接失败：" + e.getMessage());
        }
    }
}