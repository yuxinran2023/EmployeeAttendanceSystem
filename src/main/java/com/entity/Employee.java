package com.entity;

// 员工实体类（对应数据库employee表）
public class Employee {
    private int empId;       // 员工ID
    private String empNo;    // 员工编号
    private String empName;  // 员工姓名
    private String password; // 密码
    private int isAdmin;     // 是否管理员
    private String deptName; // 新增：所属部门属性
    private String accountType; // 新增：账号类型属性（对应数据库account_type字段）

    public int getEmpId() {
        return empId;
    }

    public void setEmpId(int empId) {
        this.empId = empId;
    }

    public String getEmpNo() {
        return empNo;
    }

    public void setEmpNo(String empNo) {
        this.empNo = empNo;
    }

    public String getEmpName() {
        return empName;
    }

    public void setEmpName(String empName) {
        this.empName = empName;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public int getIsAdmin() {
        return isAdmin;
    }

    public void setIsAdmin(int isAdmin) {
        this.isAdmin = isAdmin;
    }

    // 部门属性的Getter/Setter
    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String deptName) {
        this.deptName = deptName;
    }

    // 新增：账号类型属性的Getter/Setter（解决LoginServlet报错）
    public String getAccountType() {
        return accountType;
    }

    public void setAccountType(String accountType) {
        this.accountType = accountType;
    }
}