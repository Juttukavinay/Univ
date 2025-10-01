package dao;

import model.*;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TimetableEditDAO {

    public Timetable getTimetableById(int timetableId) {
        Timetable tt = null;
        String sql = "select * from timetable where timetable_id = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, timetableId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                tt = new Timetable();
                tt.setTimetableId(rs.getInt("timetable_id"));
                tt.setDeptId(rs.getInt("dept_id"));
                tt.setBatch(rs.getString("batch"));
                tt.setYear(rs.getInt("year"));
                tt.setSemester(rs.getInt("semester"));
                tt.setDay(rs.getString("day"));
                tt.setStartTime(rs.getTime("start_time"));
                tt.setEndTime(rs.getTime("end_time"));
                tt.setSubjectId(rs.getInt("subject_id"));
                tt.setFacultyId(rs.getInt("faculty_id"));
                tt.setRoomNo(rs.getString("room_no"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return tt;
    }

    public boolean updateTimetable(Timetable tt) {
        String sql = "update timetable set dept_id=?, batch=?, year=?, semester=?, day=?, start_time=?, end_time=?, subject_id=?, faculty_id=?, room_no=? where timetable_id=?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, tt.getDeptId());
            ps.setString(2, tt.getBatch());
            ps.setInt(3, tt.getYear());
            ps.setInt(4, tt.getSemester());
            ps.setString(5, tt.getDay());
            ps.setTime(6, tt.getStartTime());
            ps.setTime(7, tt.getEndTime());
            ps.setInt(8, tt.getSubjectId());
            ps.setInt(9, tt.getFacultyId());
            ps.setString(10, tt.getRoomNo());
            ps.setInt(11, tt.getTimetableId());
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Department> getAllDepartments() {
        List<Department> list = new ArrayList<>();
        String sql = "select dept_id, dept_name from department";
        try (Connection con = DBUtil.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(new Department(rs.getInt("dept_id"), rs.getString("dept_name")));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Subject> getSubjectsByDeptBatchYearSemester(int deptId, String batch, String year, String semester) {
        List<Subject> list = new ArrayList<>();
        String sql = "select subject_id, subject_name from subject where dept_id=? and batch=? and year=? and semester=?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, deptId);
            ps.setString(2, batch);
            ps.setString(3, year);
            ps.setString(4, semester);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new Subject(rs.getInt("subject_id"), rs.getString("subject_name")));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Faculty> getFacultyByDept(int deptId) {
        List<Faculty> list = new ArrayList<>();
        String sql = "select faculty_id, faculty_name from faculty where dept_id=?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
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
}
