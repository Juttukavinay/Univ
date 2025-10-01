package dao;

import model.Department;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DepartmentDAO {

    // ✅ Add new department
    public static boolean addDepartment(String deptName) {
        String sql = "INSERT INTO departments (dept_name) VALUES (?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, deptName);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ✅ Fetch all departments
    public List<Department> fetchDepartments() throws SQLException {
        List<Department> departments = new ArrayList<>();
        String sql = "SELECT * FROM departments";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Department dept = new Department();
                dept.setDeptId(rs.getInt("dept_id"));
                dept.setDeptName(rs.getString("dept_name"));
                dept.setHodId(rs.getString("hod_id")); // Set HOD ID
                dept.setHodName(getHodNameById(rs.getString("hod_id"))); // Set HOD Name based on HOD ID
                departments.add(dept);
            }
        }
        return departments;
    }

    // ✅ Get department by ID (includes HOD info)
    public static Department getDepartmentById(int deptId) {
        Department department = null;
        String sql = "SELECT * FROM departments WHERE dept_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                department = new Department();
                department.setDeptId(rs.getInt("dept_id"));
                department.setDeptName(rs.getString("dept_name"));
                String hodId = rs.getString("hod_id");
                department.setHodId(hodId);

                if (hodId != null) {
                    String hodName = getHodNameById(hodId);
                    department.setHodName(hodName);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return department;
    }

    // ✅ Get department by HOD ID
    public static Department getDepartmentByHODId(String hodId) {
        Department department = null;
        String sql = "SELECT * FROM departments WHERE hod_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, hodId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                department = new Department();
                department.setDeptId(rs.getInt("dept_id"));
                department.setDeptName(rs.getString("dept_name"));
                department.setHodId(rs.getString("hod_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return department;
    }

    // ✅ Get all departments (NON-STATIC for JSP usage)
    public List<Department> getAllDepartments() {
        List<Department> departments = new ArrayList<>();
        String sql = "SELECT * FROM departments";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Department dept = new Department();
                dept.setDeptId(rs.getInt("dept_id"));
                dept.setDeptName(rs.getString("dept_name"));
                departments.add(dept);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return departments;
    }

    // ✅ Update department HOD
    public static boolean updateDepartment(Department department) {
        boolean success = false;
        String sql = "UPDATE departments SET hod_id = ? WHERE dept_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, department.getHodId());
            stmt.setInt(2, department.getDeptId());

            int rowsAffected = stmt.executeUpdate();
            success = rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return success;
    }

    // ✅ Helper to get HOD name by faculty_id
    private static String getHodNameById(String hodId) {
        String hodName = null;
        String query = "SELECT faculty_name FROM faculty WHERE faculty_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {

            stmt.setString(1, hodId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                hodName = rs.getString("faculty_name");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return hodName;
    }

    // ✅ Get department name by department ID
    public static String getDeptNameById(int deptId) {
        String deptName = null;
        String sql = "SELECT dept_name FROM departments WHERE dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                deptName = rs.getString("dept_name");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return deptName;
    }
}
