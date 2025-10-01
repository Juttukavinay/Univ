package dao;

import model.Student;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class StudentDAO {

    public static Student authenticateStudent(String email, String rollNo) {
        Student student = null;
        String sql = "SELECT * FROM students WHERE email = ? AND roll_no = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, rollNo);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                student = extractStudentFromResultSet(rs);
                student.setRole("Student");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return student;
    }

    public static boolean saveStudent(Student student) {
        boolean isSuccess = false;
        String sql = "INSERT INTO students (roll_no, student_name, email, dept_id, batch, year, semester) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, student.getRollNo());
            stmt.setString(2, student.getStudentName());
            stmt.setString(3, student.getEmail());
            stmt.setInt(4, student.getDeptId());
            stmt.setString(5, student.getBatch());
            stmt.setInt(6, student.getYear());
            stmt.setInt(7, student.getSemester());

            isSuccess = stmt.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return isSuccess;
    }

    public static boolean insertStudent(Student s) {
        return saveStudent(s);
    }

    public static boolean saveStudentWithDeptName(Student student) {
        boolean isSaved = false;
        String query = "INSERT INTO students (roll_no, student_name, dept_id, batch, year, semester, email) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DBUtil.getConnection();
             PreparedStatement ps = connection.prepareStatement(query)) {

            ps.setString(1, student.getRollNo());
            ps.setString(2, student.getStudentName());
            ps.setInt(3, getDepartmentIdByName(student.getDeptName()));
            ps.setString(4, student.getBatch());
            ps.setInt(5, student.getYear());
            ps.setInt(6, student.getSemester());
            ps.setString(7, student.getEmail());

            isSaved = ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSaved;
    }

    public static int insertStudentsBulk(List<Student> students) {
        int count = 0;
        String sql = "INSERT INTO students (roll_no, student_name, email, dept_id, batch, year, semester) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            for (Student s : students) {
                stmt.setString(1, s.getRollNo());
                stmt.setString(2, s.getStudentName());
                stmt.setString(3, s.getEmail());
                stmt.setInt(4, s.getDeptId());
                stmt.setString(5, s.getBatch());
                stmt.setInt(6, s.getYear());
                stmt.setInt(7, s.getSemester());
                stmt.addBatch();
            }

            int[] results = stmt.executeBatch();
            for (int r : results) {
                if (r > 0) count++;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return count;
    }

    public static List<Student> getAllStudentsWithDeptName() {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT s.*, d.dept_name FROM students s JOIN departments d ON s.dept_id = d.dept_id";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Student s = new Student();
                s.setStudentId(rs.getInt("student_id"));
                s.setRollNo(rs.getString("roll_no"));
                s.setStudentName(rs.getString("student_name"));
                s.setEmail(rs.getString("email"));
                s.setDeptId(rs.getInt("dept_id"));
                s.setDeptName(rs.getString("dept_name"));
                s.setBatch(rs.getString("batch"));
                s.setYear(rs.getInt("year"));
                s.setSemester(rs.getInt("semester"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public static List<Student> getStudentsByBatch(String batch, int deptId) {
        List<Student> students = new ArrayList<>();
        String sql = "SELECT s.*, d.dept_name FROM students s JOIN departments d ON s.dept_id = d.dept_id WHERE s.batch = ? AND s.dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, batch);
            stmt.setInt(2, deptId);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = new Student();
                    s.setStudentId(rs.getInt("student_id"));
                    s.setRollNo(rs.getString("roll_no"));
                    s.setStudentName(rs.getString("student_name"));
                    s.setEmail(rs.getString("email"));
                    s.setDeptId(rs.getInt("dept_id"));
                    s.setDeptName(rs.getString("dept_name"));
                    s.setBatch(rs.getString("batch"));
                    s.setYear(rs.getInt("year"));
                    s.setSemester(rs.getInt("semester"));
                    students.add(s);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return students;
    }

    public static List<Student> getStudentsByDeptIdWithDeptName(int deptId) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT s.*, d.dept_name FROM students s JOIN departments d ON s.dept_id = d.dept_id WHERE s.dept_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Student s = new Student();
                    s.setStudentId(rs.getInt("student_id"));
                    s.setRollNo(rs.getString("roll_no"));
                    s.setStudentName(rs.getString("student_name"));
                    s.setEmail(rs.getString("email"));
                    s.setDeptId(rs.getInt("dept_id"));
                    s.setDeptName(rs.getString("dept_name"));
                    s.setBatch(rs.getString("batch"));
                    s.setYear(rs.getInt("year"));
                    s.setSemester(rs.getInt("semester"));
                    list.add(s);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public static Student getStudentById(int id) {
        Student s = null;
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT * FROM students WHERE student_id = ?")) {

            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                s = extractStudentFromResultSet(rs);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return s;
    }

    public static boolean updateStudent(Student s) {
        boolean success = false;
        String sql = "UPDATE students SET roll_no=?, student_name=?, email=?, dept_id=?, batch=?, year=?, semester=? WHERE student_id=?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, s.getRollNo());
            ps.setString(2, s.getStudentName());
            ps.setString(3, s.getEmail());
            ps.setInt(4, s.getDeptId());
            ps.setString(5, s.getBatch());
            ps.setInt(6, s.getYear());
            ps.setInt(7, s.getSemester());
            ps.setInt(8, s.getStudentId());

            success = ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return success;
    }

    public boolean deleteStudent(int studentId) {
        String sql = "DELETE FROM students WHERE student_id = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            System.err.println("SQL Error deleting student with ID " + studentId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            System.err.println("General Error deleting student with ID " + studentId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public static int getStudentCountByDepartment(int deptId) {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM students WHERE dept_id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return count;
    }

    private static int getDepartmentIdByName(String departmentName) {
        int departmentId = 0;
        String query = "SELECT dept_id FROM departments WHERE dept_name = ?";

        try (Connection connection = DBUtil.getConnection();
             PreparedStatement ps = connection.prepareStatement(query)) {

            ps.setString(1, departmentName);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                departmentId = rs.getInt("dept_id");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return departmentId;
    }

    private static Student extractStudentFromResultSet(ResultSet rs) throws SQLException {
        Student student = new Student();
        student.setStudentId(rs.getInt("student_id"));
        student.setRollNo(rs.getString("roll_no"));
        student.setStudentName(rs.getString("student_name"));
        student.setEmail(rs.getString("email"));
        student.setDeptId(rs.getInt("dept_id"));
        student.setBatch(rs.getString("batch"));
        student.setYear(rs.getInt("year"));
        student.setSemester(rs.getInt("semester"));
        return student;
    }

    public static boolean updateStudentProfile(Student student) {
        boolean updated = false;
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "UPDATE students SET student_name=?, email=?, batch=?, year=?, semester=? WHERE student_id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, student.getStudentName());
            ps.setString(2, student.getEmail());
            ps.setString(3, student.getBatch());
            ps.setInt(4, student.getYear());
            ps.setInt(5, student.getSemester());
            ps.setInt(6, student.getStudentId());
            updated = ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return updated;
    }

    public Student getStudentByRollNo(String rollNo) {
        Student student = null;
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "SELECT s.*, d.dept_name FROM students s " +
                         "JOIN departments d ON s.dept_id = d.dept_id " +
                         "WHERE s.roll_no = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, rollNo);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                student = new Student();
                student.setStudentId(rs.getInt("student_id"));
                student.setStudentName(rs.getString("student_name"));
                student.setRollNo(rs.getString("roll_no"));
                student.setEmail(rs.getString("email"));
                student.setDeptId(rs.getInt("dept_id"));
                student.setDeptName(rs.getString("dept_name"));
                student.setYear(rs.getInt("year"));
                student.setSemester(rs.getInt("semester"));
                student.setBatch(rs.getString("batch"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return student;
    }

    public static List<Student> getStudentsPaginated(int offset, int limit) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM students LIMIT ? OFFSET ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, limit);
            ps.setInt(2, offset);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(extractStudentFromResultSet(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public static String getDeptNameById(int deptId) {
        String name = "";
        String sql = "SELECT dept_name FROM departments WHERE dept_id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                name = rs.getString("dept_name");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return name;
    }

    public static List<Student> getStudentsByBranch(String deptName) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT s.*, d.dept_name FROM students s " +
                     "JOIN departments d ON s.dept_id = d.dept_id " +
                     "WHERE LOWER(d.dept_name) = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, deptName.toLowerCase());

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Student s = new Student();
                s.setStudentId(rs.getInt("student_id"));
                s.setRollNo(rs.getString("roll_no"));
                s.setStudentName(rs.getString("student_name"));
                s.setEmail(rs.getString("email"));
                s.setDeptId(rs.getInt("dept_id"));
                s.setDeptName(rs.getString("dept_name"));
                s.setBatch(rs.getString("batch"));
                s.setYear(rs.getInt("year"));
                s.setSemester(rs.getInt("semester"));
                list.add(s);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}
