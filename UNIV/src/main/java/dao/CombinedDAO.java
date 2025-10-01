package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import model.Subject;
import model.Faculty;
import util.DBUtil;

public class CombinedDAO {

    // Method to get subjects by dept, batch, year, semester
    public List<Subject> getSubjectsByDeptBatchYearSem(int deptId, String batch, int year, int semester) {
        List<Subject> list = new ArrayList<>();
        String sql = "SELECT * FROM subjects WHERE dept_id = ? AND batch = ? AND year = ? AND semester = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ps.setString(2, batch);
            ps.setInt(3, year);
            ps.setInt(4, semester);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Subject s = new Subject();
                s.setSubjectId(rs.getInt("subject_id"));
                s.setCourseTitle(rs.getString("course_title"));
                // Set other fields if needed
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Method to get faculty by dept, batch, year, semester
    public List<Faculty> getFacultyByDeptBatchYearSem(int deptId, String batch, int year, int semester) {
        List<Faculty> list = new ArrayList<>();
        String sql = "SELECT * FROM faculty WHERE dept_id = ? AND batch = ? AND year = ? AND semester = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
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
}   
