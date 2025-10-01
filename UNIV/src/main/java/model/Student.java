package model;

public class Student {

    private int studentId;
    private String rollNo;
    private String studentName;
    private String email;
    private int deptId;
    private String batch;
    private int year;
    private int semester;
    private String deptName; // For department name display
    private String role;     // For role assignment (like student login)

    // Parameterized Constructor
    public Student(int studentId, String rollNo, String studentName, String email, int deptId, String batch, int year, int semester) {
        this.studentId = studentId;
        this.rollNo = rollNo;
        this.studentName = studentName;
        this.email = email;
        this.deptId = deptId;
        this.batch = batch;
        this.year = year;
        this.semester = semester;
    }

    // Default Constructor
    public Student() {}

    // Getters and Setters
    public int getStudentId() {
        return studentId;
    }

    public void setStudentId(int studentId) {
        this.studentId = studentId;
    }

    public String getRollNo() {
        return rollNo;
    }

    public void setRollNo(String rollNo) {
        this.rollNo = rollNo;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int deptId) {
        this.deptId = deptId;
    }

    public String getBatch() {
        return batch;
    }

    public void setBatch(String batch) {
        this.batch = batch;
    }

    public int getYear() {
        return year;
    }

    public void setYear(int year) {
        this.year = year;
    }

    public int getSemester() {
        return semester;
    }

    public void setSemester(int semester) {
        this.semester = semester;
    }

    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String deptName) {
        this.deptName = deptName;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }
}
