package model;

import java.util.Date;
import java.sql.Time;

public class Attendance {

    // ==== Student-wise Attendance Fields ====
    private int attendanceId;
    private int timetableId;
    private int studentId;
    private Date date;
    private String status;        // "Present" or "Absent"
    private int markedBy;         // Faculty ID who marked attendance
    private Date markedAt;

    private String studentName;
    private String rollNo;

    // ==== Summary Attendance Fields ====
    private int deptId;
    private String deptName;
    private String batch;
    private int year;
    private int semester;

    private int subjectId;
    private int facultyId;

    private Time startTime;
    private Time endTime;

    private int totalStudents;
    private int presentCount;
    private int totalPresent;
    private int totalAbsent;
    private int classesHeld;
    private int totalClasses;

    // ==== Optional display fields ====
    private String subjectName;
    private String facultyName;

    // ==== Constructors ====

    // Default constructor
    public Attendance() {}

    // Constructor for individual student attendance record
    public Attendance(int attendanceId, int timetableId, int studentId, Date date, String status, int markedBy, Date markedAt) {
        this.attendanceId = attendanceId;
        this.timetableId = timetableId;
        this.studentId = studentId;
        this.date = date;
        this.status = status;
        this.markedBy = markedBy;
        this.markedAt = markedAt;
    }

    // Constructor for attendance summary with date/time fields
    public Attendance(int attendanceId, int deptId, String batch, String subjectName, String facultyName,
                      Date date, Time startTime, Time endTime, int totalStudents, int presentCount) {
        this.attendanceId = attendanceId;
        this.deptId = deptId;
        this.batch = batch;
        this.subjectName = subjectName;
        this.facultyName = facultyName;
        this.date = date;
        this.startTime = startTime;
        this.endTime = endTime;
        this.totalStudents = totalStudents;
        this.presentCount = presentCount;
    }

    // Constructor for batch-wise summary
    public Attendance(String batch, int year, int semester, int totalStudents, int presentCount) {
        this.batch = batch;
        this.year = year;
        this.semester = semester;
        this.totalStudents = totalStudents;
        this.presentCount = presentCount;
    }

    // Constructor for subject-wise / faculty-wise summary
    public Attendance(String subjectName, String facultyName, int classesHeld, int presentCount) {
        this.subjectName = subjectName;
        this.facultyName = facultyName;
        this.classesHeld = classesHeld;
        this.presentCount = presentCount;
    }

    // ==== Getters and Setters ====

    public int getAttendanceId() { return attendanceId; }
    public void setAttendanceId(int attendanceId) { this.attendanceId = attendanceId; }

    public int getTimetableId() { return timetableId; }
    public void setTimetableId(int timetableId) { this.timetableId = timetableId; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public Date getDate() { return date; }
    public void setDate(Date date) { this.date = date; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getMarkedBy() { return markedBy; }
    public void setMarkedBy(int markedBy) { this.markedBy = markedBy; }

    public Date getMarkedAt() { return markedAt; }
    public void setMarkedAt(Date markedAt) { this.markedAt = markedAt; }

    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }

    public String getRollNo() { return rollNo; }
    public void setRollNo(String rollNo) { this.rollNo = rollNo; }

    public int getDeptId() { return deptId; }
    public void setDeptId(int deptId) { this.deptId = deptId; }

    public String getDeptName() { return deptName; }
    public void setDeptName(String deptName) { this.deptName = deptName; }

    public String getBatch() { return batch; }
    public void setBatch(String batch) { this.batch = batch; }

    public int getYear() { return year; }
    public void setYear(int year) { this.year = year; }

    public int getSemester() { return semester; }
    public void setSemester(int semester) { this.semester = semester; }

    public int getSubjectId() { return subjectId; }
    public void setSubjectId(int subjectId) { this.subjectId = subjectId; }

    public int getFacultyId() { return facultyId; }
    public void setFacultyId(int facultyId) { this.facultyId = facultyId; }

    public Time getStartTime() { return startTime; }
    public void setStartTime(Time startTime) { this.startTime = startTime; }

    public Time getEndTime() { return endTime; }
    public void setEndTime(Time endTime) { this.endTime = endTime; }

    public int getTotalStudents() { return totalStudents; }
    public void setTotalStudents(int totalStudents) { this.totalStudents = totalStudents; }

    public int getPresentCount() { return presentCount; }
    public void setPresentCount(int presentCount) { this.presentCount = presentCount; }

    public int getTotalPresent() { return totalPresent; }
    public void setTotalPresent(int totalPresent) { this.totalPresent = totalPresent; }

    public int getTotalAbsent() { return totalAbsent; }
    public void setTotalAbsent(int totalAbsent) { this.totalAbsent = totalAbsent; }

    public int getClassesHeld() { return classesHeld; }
    public void setClassesHeld(int classesHeld) { this.classesHeld = classesHeld; }

    public int getTotalClasses() { return totalClasses; }
    public void setTotalClasses(int totalClasses) { this.totalClasses = totalClasses; }

    public String getSubjectName() { return subjectName; }
    public void setSubjectName(String subjectName) { this.subjectName = subjectName; }

    public String getFacultyName() { return facultyName; }
    public void setFacultyName(String facultyName) { this.facultyName = facultyName; }

    // ==== Utility Methods ====

    public int getAttendancePercentage() {
        if (classesHeld > 0 && totalStudents > 0) {
            return (int) ((presentCount * 100.0f) / (classesHeld * totalStudents));
        } else if (totalStudents > 0) {
            return (int) ((presentCount * 100.0f) / totalStudents);
        }
        return 0;
    }

    public int getAbsentCount() {
        return totalStudents - presentCount;
    }
}
