package com.entity;

import java.util.Date;

/**
 * 考勤记录实体类：封装考勤记录所有字段，对应数据库attendance表
 */
public class AttendanceRecord {
    // 对应数据库attendance表的字段（完全匹配）
    private Integer attId;     // 记录编号（主键，自增）对应att_id
    private String empNo;      // 员工编号 对应emp_no
    private Date attDate;      // 考勤日期 对应att_date
    private String attStatus;  // 考勤状态（出勤/请假等） 对应att_status
    private String leaveReason;// 请假理由 对应leave_reason
    private String attType;    // 考勤类型（打卡/请假） 扩展字段
    private Date attDatetime;  // 新增：考勤精准时间（时分秒）对应att_datetime

    // 无参构造器
    public AttendanceRecord() {
    }

    // 有参构造器（包含精准时间）
    public AttendanceRecord(String empNo, Date attDate, String attStatus, String leaveReason, String attType, Date attDatetime) {
        this.empNo = empNo;
        this.attDate = attDate;
        this.attStatus = attStatus;
        this.leaveReason = leaveReason;
        this.attType = attType;
        this.attDatetime = attDatetime;
    }

    // 所有字段的Getter/Setter方法
    public Integer getAttId() {
        return attId;
    }

    public void setAttId(Integer attId) {
        this.attId = attId;
    }

    public String getEmpNo() {
        return empNo;
    }

    public void setEmpNo(String empNo) {
        this.empNo = empNo;
    }

    public Date getAttDate() {
        return attDate;
    }

    public void setAttDate(Date attDate) {
        this.attDate = attDate;
    }

    public String getAttStatus() {
        return attStatus;
    }

    public void setAttStatus(String attStatus) {
        this.attStatus = attStatus;
    }

    public String getLeaveReason() {
        return leaveReason;
    }

    public void setLeaveReason(String leaveReason) {
        this.leaveReason = leaveReason;
    }

    public String getAttType() {
        return attType;
    }

    public void setAttType(String attType) {
        this.attType = attType;
    }

    // 新增：精准时间的Getter/Setter
    public Date getAttDatetime() {
        return attDatetime;
    }

    public void setAttDatetime(Date attDatetime) {
        this.attDatetime = attDatetime;
    }
}