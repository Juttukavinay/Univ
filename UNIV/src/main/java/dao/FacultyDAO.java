package dao;

import model.Faculty;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FacultyDAO {

    // ✅ Add a new faculty member
    public static boolean addFaculty(Faculty faculty) {
        boolean success = false;
        String sql = "INSERT INTO faculty (faculty_name, email, password, role, dept_id) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, faculty.getFacultyName());
            stmt.setString(2, faculty.getEmail());
            stmt.setString(3, faculty.getPassword());
            stmt.setString(4, faculty.getRole());
            stmt.setInt(5, faculty.getDeptId());

            int rows = stmt.executeUpdate();
            success = rows > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    public List<Faculty> getFacultyByDeptBatchYearSem(String deptId, String batch, int year, int semester) {
        List<Faculty> list = new ArrayList<>();
        String sql = "SELECT * FROM faculty WHERE dept_id = ? AND batch = ? AND year = ? AND semester = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, deptId);
            ps.setString(2, batch);
            ps.setInt(3, year);
            ps.setInt(4, semester);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Faculty faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                // Set other fields if needed
                list.add(faculty);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public static boolean insertFaculty(Faculty faculty) {
        return addFaculty(faculty);
    }

    public static Faculty authenticateFaculty(String email, String password) {
        Faculty faculty = null;
        String sql = "SELECT * FROM faculty WHERE email = ? AND password = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            stmt.setString(2, password);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                faculty.setEmail(rs.getString("email"));
                faculty.setPassword(rs.getString("password"));
                faculty.setRole(rs.getString("role"));
                faculty.setDeptId(rs.getInt("dept_id"));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return faculty;
    }

    public static List<Faculty> getAllFaculty() {
        List<Faculty> facultyList = new ArrayList<>();
        String sql = "SELECT * FROM faculty";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Faculty faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                faculty.setEmail(rs.getString("email"));
                faculty.setRole(rs.getString("role"));
                faculty.setDeptId(rs.getInt("dept_id"));
                faculty.setPassword(rs.getString("password"));
                facultyList.add(faculty);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return facultyList;
    }

    public List<Faculty> getAllFaculties() throws SQLException {
        List<Faculty> facultyList = new ArrayList<>();
        String sql = "SELECT faculty_id, faculty_name, email, password, role, dept_id, dept_name FROM faculty"; 

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Faculty faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                faculty.setEmail(rs.getString("email"));
                faculty.setPassword(rs.getString("password"));
                faculty.setRole(rs.getString("role"));
                faculty.setDeptId(rs.getInt("dept_id"));
                faculty.setDeptName(rs.getString("dept_name"));
                facultyList.add(faculty);
            }
        }
        return facultyList;
    }

    public static List<Faculty> getAllFacultyWithDeptName() {
        List<Faculty> facultyList = new ArrayList<>();
        String sql = "SELECT f.*, d.dept_name FROM faculty f LEFT JOIN departments d ON f.dept_id = d.dept_id";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Faculty faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                faculty.setEmail(rs.getString("email"));
                faculty.setRole(rs.getString("role"));
                faculty.setPassword(rs.getString("password"));
                faculty.setDeptId(rs.getInt("dept_id"));
                faculty.setDeptName(rs.getString("dept_name"));
                facultyList.add(faculty);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return facultyList;
    }

    public static List<Faculty> getFacultyByDept(int deptId) {
        List<Faculty> list = new ArrayList<>();
        String sql = "SELECT * FROM faculty WHERE dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            ResultSet rs = stmt.executeQuery();

            while (rs.next()) {
                Faculty f = new Faculty();
                f.setFacultyId(rs.getInt("faculty_id"));
                f.setFacultyName(rs.getString("faculty_name"));
                f.setEmail(rs.getString("email"));
                f.setRole(rs.getString("role"));
                f.setPassword(rs.getString("password"));
                f.setDeptId(rs.getInt("dept_id"));
                list.add(f);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public static List<Faculty> getFacultyByDeptWithDeptName(int deptId) {
        List<Faculty> list = new ArrayList<>();
        String sql = "SELECT f.*, d.dept_name FROM faculty f " +
                     "JOIN departments d ON f.dept_id = d.dept_id WHERE f.dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Faculty f = new Faculty();
                    f.setFacultyId(rs.getInt("faculty_id"));
                    f.setFacultyName(rs.getString("faculty_name"));
                    f.setEmail(rs.getString("email"));
                    f.setRole(rs.getString("role"));
                    f.setPassword(rs.getString("password"));
                    f.setDeptId(rs.getInt("dept_id"));
                    f.setDeptName(rs.getString("dept_name"));
                    list.add(f);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public static Faculty getFacultyById(String facultyId) {
        Faculty faculty = null;
        String sql = "SELECT f.*, d.dept_name FROM faculty f " +
                     "LEFT JOIN departments d ON f.dept_id = d.dept_id " +
                     "WHERE f.faculty_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, Integer.parseInt(facultyId));
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                faculty = new Faculty();
                faculty.setFacultyId(rs.getInt("faculty_id"));
                faculty.setFacultyName(rs.getString("faculty_name"));
                faculty.setEmail(rs.getString("email"));
                faculty.setPassword(rs.getString("password"));
                faculty.setRole(rs.getString("role"));
                faculty.setDeptId(rs.getInt("dept_id"));
                faculty.setDeptName(rs.getString("dept_name"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return faculty;
    }

    public static boolean updateFaculty(Faculty faculty) {
        String updateQuery = "UPDATE faculty SET faculty_name = ?, email = ?, role = ?, password = ?, dept_id = ? WHERE faculty_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(updateQuery)) {

            stmt.setString(1, faculty.getFacultyName());
            stmt.setString(2, faculty.getEmail());
            stmt.setString(3, faculty.getRole());
            stmt.setString(4, faculty.getPassword());
            stmt.setInt(5, faculty.getDeptId());
            stmt.setInt(6, faculty.getFacultyId());

            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean deleteFaculty(int facultyId) throws SQLException {
        String sql = "DELETE FROM faculty WHERE faculty_id = ?";
        boolean rowAffected = false;

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, facultyId);
            int affectedRows = ps.executeUpdate();
            rowAffected = affectedRows > 0;

        } catch (SQLException e) {
            System.err.println("SQL Error deleting faculty with ID " + facultyId + ": " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
        return rowAffected;
    }

    public static String getDeptNameById(int deptId) {
        String deptName = null;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT dept_name FROM departments WHERE dept_id = ?")) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                deptName = rs.getString("dept_name");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return deptName;
    }

    public static int getFacultyCountByDepartment(int deptId) {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM faculty WHERE dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, deptId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    public List<Faculty> fetchFacultyByDepartmentId(int deptId) {
        List<Faculty> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection()) {
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM faculty WHERE dept_id=?");
            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new Faculty(rs.getInt("faculty_id"), rs.getString("faculty_name")));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public static boolean updateFacultyProfile(Faculty faculty) {
        String sql = "UPDATE faculty SET faculty_name = ?, email = ?, password = ? WHERE faculty_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, faculty.getFacultyName());
            ps.setString(2, faculty.getEmail());
            ps.setString(3, faculty.getPassword());
            ps.setInt(4, faculty.getFacultyId());

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public Faculty getHodByDeptId(int deptId) {
        Faculty hod = null;
        String sql = "SELECT * FROM faculty WHERE dept_id = ? AND role = 'HOD' LIMIT 1";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                hod = new Faculty();
                hod.setFacultyId(rs.getInt("faculty_id"));
                hod.setFacultyName(rs.getString("faculty_name"));
                hod.setEmail(rs.getString("email"));
                hod.setRole(rs.getString("role"));
                hod.setDeptId(rs.getInt("dept_id"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return hod;
    }

    public boolean updateFacultyRole(int facultyId, String role) {
        String sql = "UPDATE faculty SET role = ? WHERE faculty_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, role);
            ps.setInt(2, facultyId);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
