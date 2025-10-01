package model;

/**
 * Represents a faculty member in the university system.
 */
public class Faculty {
    private int facultyId;
    private String facultyName;
    private String email;
    private String password;
    private String role;
    private int deptId;
    private String deptName;

    // ✅ Default Constructor
    public Faculty() {}

    // ✅ Constructor for dropdown or minimal info
    public Faculty(int facultyId, String facultyName) {
        this.facultyId = facultyId;
        this.facultyName = facultyName;
    }

    // ✅ Constructor with String parameters (commonly used in Servlet form handling)
    public Faculty(String facultyId, String facultyName, String email, String role, String password, String deptId) {
        this.facultyId = Integer.parseInt(facultyId);
        this.facultyName = facultyName;
        this.email = email;
        this.role = role;
        this.password = password;
        this.deptId = Integer.parseInt(deptId);
    }

    // ✅ Constructor with int parameters (commonly used when retrieving from DB)
    public Faculty(int facultyId, String facultyName, String email, String password, String role, int deptId) {
        this.facultyId = facultyId;
        this.facultyName = facultyName;
        this.email = email;
        this.password = password;
        this.role = role;
        this.deptId = deptId;
    }

    // ✅ Constructor with int parameters (different order, used in older DAO code)
    public Faculty(int facultyId, String facultyName, int deptId, String email, String password, String role) {
        this.facultyId = facultyId;
        this.facultyName = facultyName;
        this.deptId = deptId;
        this.email = email;
        this.password = password;
        this.role = role;
    }

    // ✅ Full Constructor with deptName (used for joins with department)
    public Faculty(int facultyId, String facultyName, String email, String password, String role, int deptId, String deptName) {
        this.facultyId = facultyId;
        this.facultyName = facultyName;
        this.email = email;
        this.password = password;
        this.role = role;
        this.deptId = deptId;
        this.deptName = deptName;
    }

    // ✅ Getters and Setters
    public int getFacultyId() {
        return facultyId;
    }

    public void setFacultyId(int facultyId) {
        this.facultyId = facultyId;
    }

    public String getFacultyName() {
        return facultyName;
    }

    public void setFacultyName(String facultyName) {
        this.facultyName = facultyName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int deptId) {
        this.deptId = deptId;
    }

    public String getDeptName() {
        return deptName;
    }

    public void setDeptName(String deptName) {
        this.deptName = deptName;
    }

    // ✅ Convenience method for display
    public String getName() {
        return facultyName;
    }

    // ✅ Debug string
    @Override
    public String toString() {
        return "Faculty{" +
               "facultyId=" + facultyId +
               ", facultyName='" + facultyName + '\'' +
               ", email='" + email + '\'' +
               ", role='" + role + '\'' +
               ", deptId=" + deptId +
               ", deptName='" + deptName + '\'' +
               '}';
    }
}
