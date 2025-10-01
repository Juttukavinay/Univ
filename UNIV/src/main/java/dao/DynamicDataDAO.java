package dao;

import java.sql.*;

import java.io.PrintWriter;

public class DynamicDataDAO {

    public void getDepartments(Connection conn, PrintWriter out) throws SQLException {
        String sql = "SELECT dept_id, dept_name FROM departments ORDER BY dept_name";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            out.println("<option value=''>-- Select Department --</option>");
            while (rs.next()) {
                out.printf("<option value='%d'>%s</option>", rs.getInt("dept_id"), rs.getString("dept_name"));
            }
        }
    }

    public void getBatches(Connection conn, PrintWriter out, int deptId) throws SQLException {
        String sql = "SELECT DISTINCT batch FROM subjects WHERE dept_id = ? ORDER BY batch";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                out.println("<option value=''>-- Select Batch --</option>");
                while (rs.next()) {
                    out.printf("<option value='%s'>%s</option>", rs.getString("batch"), rs.getString("batch"));
                }
            }
        }
    }

    public void getYears(Connection conn, PrintWriter out, int deptId, String batch) throws SQLException {
        String sql = "SELECT DISTINCT year FROM subjects WHERE dept_id = ? AND batch = ? ORDER BY year";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            ps.setString(2, batch);
            try (ResultSet rs = ps.executeQuery()) {
                out.println("<option value=''>-- Select Year --</option>");
                while (rs.next()) {
                    out.printf("<option value='%d'>%d</option>", rs.getInt("year"), rs.getInt("year"));
                }
            }
        }
    }

    public void getSemesters(Connection conn, PrintWriter out, int deptId, String batch, int year) throws SQLException {
        String sql = "SELECT DISTINCT semester FROM subjects WHERE dept_id = ? AND batch = ? AND year = ? ORDER BY semester";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            ps.setString(2, batch);
            ps.setInt(3, year);
            try (ResultSet rs = ps.executeQuery()) {
                out.println("<option value=''>-- Select Semester --</option>");
                while (rs.next()) {
                    out.printf("<option value='%d'>%d</option>", rs.getInt("semester"), rs.getInt("semester"));
                }
            }
        }
    }

    public void getSubjects(Connection conn, PrintWriter out, int deptId, String batch, int year, int semester) throws SQLException {
        String sql = "SELECT subject_id, course_title FROM subjects WHERE dept_id = ? AND batch = ? AND year = ? AND semester = ? ORDER BY course_title";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            ps.setString(2, batch);
            ps.setInt(3, year);
            ps.setInt(4, semester);
            try (ResultSet rs = ps.executeQuery()) {
                out.println("<option value=''>-- Select Subject --</option>");
                while (rs.next()) {
                    out.printf("<option value='%d'>%s</option>", rs.getInt("subject_id"), rs.getString("course_title"));
                }
            }
        }
    }

    public void getFaculty(Connection conn, PrintWriter out, int deptId) throws SQLException {
        String sql = "SELECT faculty_id, faculty_name FROM faculty WHERE dept_id = ? AND role IN ('Faculty', 'HOD') ORDER BY faculty_name";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                out.println("<option value=''>-- Select Faculty --</option>");
                while (rs.next()) {
                    out.printf("<option value='%d'>%s</option>", rs.getInt("faculty_id"), rs.getString("faculty_name"));
                }
            }
        }
    }
}