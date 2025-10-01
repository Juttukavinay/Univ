package model;

public class Department {
    private int deptId;
    private String deptName;
    private String hodId;  // HOD ID
    private String hodName; // HOD Name

    // Default cThe method setName(String) is undefined for the type Departmentonstructor
    public Department() {
    }

    // Constructor with deptId and deptName
    public Department(int deptId, String deptName) {
        this.deptId = deptId;
        this.deptName = deptName;
    }

    // Constructor with all fields
    public Department(int deptId, String deptName, String hodId, String hodName) {
        this.deptId = deptId;
        this.deptName = deptName;
        this.hodId = hodId;
        this.hodName = hodName;
    }

    // Getters and Setters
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

    public String getHodId() {
        return hodId;
    }

    public void setHodId(String hodId) {
        this.hodId = hodId;
    }

    public String getHodName() {
        return hodName;
    }

    public void setHodName(String hodName) {
        this.hodName = hodName;
    }
    
    // Optional: Override toString for easy string representation
    @Override
    public String toString() {
        return "Department [deptId=" + deptId + ", deptName=" + deptName + ", hodId=" + hodId + ", hodName=" + hodName + "]";
    }
}
