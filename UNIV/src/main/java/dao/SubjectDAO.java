package dao;

import model.Subject;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SubjectDAO {

    // SQL Queries
    private static final String INSERT_SUBJECT_SQL =
            "INSERT INTO subjects (course_code, course_title, dept_id, batch, year, semester, lecture_hours, tutorial_hours, practical_hours, credits, category) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
    private static final String UPDATE_SUBJECT_SQL =
            "UPDATE subjects SET course_code=?, course_title=?, batch=?, year=?, semester=?, credits=?, category=? WHERE subject_id=?";
    private static final String DELETE_SUBJECT_SQL = "DELETE FROM subjects WHERE subject_id=?";
    private static final String GET_ALL_SUBJECTS_SQL = "SELECT * FROM subjects";
    private static final String GET_SUBJECTS_BY_DEPT_ID_SQL = "SELECT * FROM subjects WHERE dept_id=?";
    private static final String GET_SUBJECT_BY_ID_SQL = "SELECT * FROM subjects WHERE subject_id=?";

    // Add a new subject
    public boolean addSubject(Subject subject) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT_SUBJECT_SQL)) {

            stmt.setString(1, subject.getCourseCode());
            stmt.setString(2, subject.getCourseTitle());
            stmt.setInt(3, subject.getDeptId());
            stmt.setString(4, subject.getBatch());
            stmt.setInt(5, subject.getYear());
            stmt.setInt(6, subject.getSemester());
            stmt.setInt(7, subject.getLectureHours());
            stmt.setInt(8, subject.getTutorialHours());
            stmt.setInt(9, subject.getPracticalHours());
            stmt.setBigDecimal(10, subject.getCredits());
            stmt.setString(11, subject.getCategory());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Update subject
    public static boolean updateSubject(Subject subject) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE_SUBJECT_SQL)) {

            stmt.setString(1, subject.getCourseCode());
            stmt.setString(2, subject.getCourseTitle());
            stmt.setString(3, subject.getBatch());
            stmt.setInt(4, subject.getYear());
            stmt.setInt(5, subject.getSemester());
            stmt.setBigDecimal(6, subject.getCredits());
            stmt.setString(7, subject.getCategory());
            stmt.setInt(8, subject.getSubjectId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Delete subject by ID
    public static boolean deleteSubject(int subjectId) throws SQLException {
        String sql = "DELETE FROM subjects WHERE subject_id = ?"; // Adjust table name if different
        boolean rowAffected = false;

        try (Connection con =  DBUtil.getConnection(); // Get database connection
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, subjectId);

            int affectedRows = ps.executeUpdate();
            rowAffected = affectedRows > 0;

        } catch (SQLException e) {
            System.err.println("SQL Error deleting subject with ID " + subjectId + ": " + e.getMessage());
            e.printStackTrace();
            throw e; // Re-throw the exception to be caught by the servlet for specific error handling
        }
        return rowAffected;
    }

    // Get all subjects
    public List<Subject> getAllSubjects() {
        List<Subject> subjects = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(GET_ALL_SUBJECTS_SQL);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                subjects.add(extractSubject(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return subjects;
    }

    // Get subject by ID
    public static Subject getSubjectById(int subjectId) {
        Subject subject = null;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(GET_SUBJECT_BY_ID_SQL)) {

            stmt.setInt(1, subjectId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    subject = extractSubject(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return subject;
    }

    // Get subjects by department ID
    public List<Subject> getSubjectsByDeptId(int deptId) {
        List<Subject> subjects = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(GET_SUBJECTS_BY_DEPT_ID_SQL)) {

            stmt.setInt(1, deptId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    subjects.add(extractSubject(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return subjects;
    }

    // Lightweight subjects (for dropdowns)
    public List<Subject> getSubjectsByDept(int deptId) {
        List<Subject> list = new ArrayList<>();
        String sql = "SELECT subject_id, course_title, batch, year, semester FROM subjects WHERE dept_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Subject(
                            rs.getInt("subject_id"),
                            rs.getString("course_title"),
                            rs.getString("batch"),
                            rs.getInt("year"),
                            rs.getInt("semester")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get subjects by department, year, semester
    public List<Subject> getSubjectsByDeptYearSem(int deptId, int year, int semester) {
        List<Subject> subjects = new ArrayList<>();
        String sql = "SELECT * FROM subjects WHERE dept_id = ? AND year = ? AND semester = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            stmt.setInt(2, year);
            stmt.setInt(3, semester);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    subjects.add(extractSubject(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return subjects;
    }

    // Get subjects by department and semester
    public List<Subject> getSubjectsByDeptAndSem(int deptId, int semester) {
        List<Subject> subjects = new ArrayList<>();
        String sql = "SELECT * FROM subjects WHERE dept_id = ? AND semester = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            stmt.setInt(2, semester);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Subject s = new Subject();
                    s.setSubjectId(rs.getInt("subject_id"));
                    s.setCourseTitle(rs.getString("course_title"));
                    s.setDeptId(rs.getInt("dept_id"));
                    s.setSemester(rs.getInt("semester"));
                    subjects.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return subjects;
    }

    // Get subjects by dept, batch, year, and semester
    public List<Subject> getSubjectsByDeptBatchYearSem(String deptId, String batch, int year, int semester) {
        List<Subject> list = new ArrayList<>();
        String sql = "SELECT * FROM subjects WHERE dept_id = ? AND batch = ? AND year = ? AND semester = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, deptId);
            ps.setString(2, batch);
            ps.setInt(3, year);
            ps.setInt(4, semester);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Subject s = new Subject();
                s.setSubjectId(rs.getInt("subject_id"));
                s.setCourseTitle(rs.getString("course_title"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get distinct batches for a department
    public List<String> getBatchesByDept(int deptId) {
        List<String> batches = new ArrayList<>();
        String query = "SELECT DISTINCT batch FROM subjects WHERE dept_id = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    batches.add(rs.getString("batch"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return batches;
    }

    // Get distinct years for a department
    public List<Integer> getYearsByDept(int deptId) {
        List<Integer> years = new ArrayList<>();
        String query = "SELECT DISTINCT year FROM subjects WHERE dept_id = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    years.add(rs.getInt("year"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return years;
    }

    // Get distinct semesters for a department
    public List<Integer> getSemestersByDept(int deptId) {
        List<Integer> semesters = new ArrayList<>();
        String query = "SELECT DISTINCT semester FROM subjects WHERE dept_id = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    semesters.add(rs.getInt("semester"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return semesters;
    }

    // Helper method to create a Subject object from ResultSet
    private static Subject extractSubject(ResultSet rs) throws SQLException {
        Subject s = new Subject();
        s.setSubjectId(rs.getInt("subject_id"));
        s.setCourseCode(rs.getString("course_code"));
        s.setCourseTitle(rs.getString("course_title"));
        s.setDeptId(rs.getInt("dept_id"));
        s.setBatch(rs.getString("batch"));
        s.setYear(rs.getInt("year"));
        s.setSemester(rs.getInt("semester"));
        s.setLectureHours(rs.getInt("lecture_hours"));
        s.setTutorialHours(rs.getInt("tutorial_hours"));
        s.setPracticalHours(rs.getInt("practical_hours"));
        s.setCredits(rs.getBigDecimal("credits"));
        s.setCategory(rs.getString("category"));
        return s;
    }
}
