package dao;

import model.Department;
import model.Faculty;
import model.Subject;
import model.Timetable;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class TimetableDAO {

    private Connection connection;

    public TimetableDAO() {
        try {
            this.connection = DBUtil.getConnection();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Unable to establish database connection", e);
        }
    }
    public boolean insertTimetable(Timetable t) {
        String query = "INSERT INTO timetable (dept_id, batch, year, semester, day, start_time, end_time, subject_id, faculty_id, room_no) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, t.getDeptId());
            ps.setString(2, t.getBatch());
            ps.setInt(3, t.getYear());
            ps.setInt(4, t.getSemester());
            ps.setString(5, t.getDay());
            ps.setTime(6, t.getStartTime());
            ps.setTime(7, t.getEndTime());
            ps.setInt(8, t.getSubjectId());
            ps.setInt(9, t.getFacultyId());
            ps.setString(10, t.getRoomNo());

            return ps.executeUpdate() > 0;

        } catch (SQLIntegrityConstraintViolationException e) {
            System.out.println("Duplicate entry for same time slot: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    





    // Method to get a timetable by its ID (Old)
    public Timetable getTimetableById(int timetableId) {
        Timetable timetable = null;
        String query = "SELECT t.*, s.course_title, f.faculty_name " +
                       "FROM timetable t " +
                       "JOIN subjects s ON t.subject_id = s.subject_id " +
                       "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                       "WHERE t.timetable_id = ?";

        try (PreparedStatement stmt = connection.prepareStatement(query)) {
            stmt.setInt(1, timetableId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    timetable = new Timetable(
                        rs.getInt("timetable_id"),
                        rs.getInt("dept_id"),
                        rs.getString("batch"),
                        rs.getInt("year"),
                        rs.getInt("semester"),
                        rs.getString("day"),
                        rs.getTime("start_time"),
                        rs.getTime("end_time"),
                        rs.getInt("subject_id"),
                        rs.getInt("faculty_id"),
                        rs.getString("room_no"),
                        rs.getString("course_title"),
                        rs.getString("faculty_name")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetable;
    }

    // Method to update the timetable in the database (Old)
   
    public boolean updateTimetable(Timetable t) {
        String query = "UPDATE timetable SET day=?, start_time=?, end_time=?, room_no=?, subject_id=?, faculty_id=? WHERE timetable_id=?";
        try (PreparedStatement stmt = connection.prepareStatement(query)) {
            stmt.setString(1, t.getDay());
            stmt.setTime(2, t.getStartTime());
            stmt.setTime(3, t.getEndTime());
            stmt.setString(4, t.getRoomNo());
            stmt.setInt(5, t.getSubjectId());
            stmt.setInt(6, t.getFacultyId());
            stmt.setInt(7, t.getTimetableId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Method to add a new timetable (New)

    public boolean addTimetable(Timetable t) {
        String query = "INSERT INTO timetable (dept_id, batch, year, semester, day, start_time, end_time, subject_id, faculty_id, room_no) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, t.getDeptId());
            ps.setString(2, t.getBatch());
            ps.setInt(3, t.getYear());
            ps.setInt(4, t.getSemester());
            ps.setString(5, t.getDay());
            ps.setTime(6, t.getStartTime());
            ps.setTime(7, t.getEndTime());
            ps.setInt(8, t.getSubjectId());
            ps.setInt(9, t.getFacultyId());
            ps.setString(10, t.getRoomNo());

            return ps.executeUpdate() > 0;

        } catch (SQLIntegrityConstraintViolationException e) {
            System.out.println("Duplicate timetable entry: " + e.getMessage());
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }



    // Method to get all timetables (New)
    public List<Timetable> getAllTimetables() {
        List<Timetable> timetables = new ArrayList<>();
        String query = "SELECT t.*, s.course_title, f.faculty_name " +
                       "FROM timetable t " +
                       "JOIN subjects s ON t.subject_id = s.subject_id " +
                       "JOIN faculty f ON t.faculty_id = f.faculty_id";

        try (PreparedStatement stmt = connection.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Timetable timetable = new Timetable(
                    rs.getInt("timetable_id"),
                    rs.getInt("dept_id"),
                    rs.getString("batch"),
                    rs.getInt("year"),
                    rs.getInt("semester"),
                    rs.getString("day"),
                    rs.getTime("start_time"),
                    rs.getTime("end_time"),
                    rs.getInt("subject_id"),
                    rs.getInt("faculty_id"),
                    rs.getString("room_no"),
                    rs.getString("course_title"),
                    rs.getString("faculty_name")
                );
                timetables.add(timetable);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetables;
    }

    // Method to get timetables by department ID (New)
    public List<Timetable> getTimetablesByDeptId(int deptId) {
        List<Timetable> timetables = new ArrayList<>();
        String query = "SELECT t.*, s.course_title, f.faculty_name " +
                       "FROM timetable t " +
                       "JOIN subjects s ON t.subject_id = s.subject_id " +
                       "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                       "WHERE t.dept_id = ?";

        try (PreparedStatement stmt = connection.prepareStatement(query)) {
            stmt.setInt(1, deptId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Timetable timetable = new Timetable(
                        rs.getInt("timetable_id"),
                        rs.getInt("dept_id"),
                        rs.getString("batch"),
                        rs.getInt("year"),
                        rs.getInt("semester"),
                        rs.getString("day"),
                        rs.getTime("start_time"),
                        rs.getTime("end_time"),
                        rs.getInt("subject_id"),
                        rs.getInt("faculty_id"),
                        rs.getString("room_no"),
                        rs.getString("course_title"),
                        rs.getString("faculty_name")
                    );
                    timetables.add(timetable);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetables;
    }

    // Method to get timetables by department and batch (New)
    public List<Timetable> getTimetablesByDeptAndBatch(int deptId, String batch) {
        List<Timetable> timetables = new ArrayList<>();
        String query = "SELECT t.*, s.course_title, f.faculty_name " +
                       "FROM timetable t " +
                       "JOIN subjects s ON t.subject_id = s.subject_id " +
                       "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                       "WHERE t.dept_id = ? AND t.batch = ?";

        try (PreparedStatement stmt = connection.prepareStatement(query)) {
            stmt.setInt(1, deptId);
            stmt.setString(2, batch);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Timetable timetable = new Timetable(
                        rs.getInt("timetable_id"),
                        rs.getInt("dept_id"),
                        rs.getString("batch"),
                        rs.getInt("year"),
                        rs.getInt("semester"),
                        rs.getString("day"),
                        rs.getTime("start_time"),
                        rs.getTime("end_time"),
                        rs.getInt("subject_id"),
                        rs.getInt("faculty_id"),
                        rs.getString("room_no"),
                        rs.getString("course_title"),
                        rs.getString("faculty_name")
                    );
                    timetables.add(timetable);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetables;
    }

    // Method to get timetable for faculty (New)
    public List<Timetable> getTimetableForFaculty(int facultyId) {
        List<Timetable> list = new ArrayList<>();
        String sql = "SELECT t.*, s.course_title, f.faculty_name " +
                     "FROM timetable t " +
                     "JOIN subjects s ON t.subject_id = s.subject_id " +
                     "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                     "WHERE t.faculty_id = ? " +
                     "ORDER BY FIELD(t.day, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'), t.start_time";

        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, facultyId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable(
                    rs.getInt("timetable_id"),
                    rs.getInt("dept_id"),
                    rs.getString("batch"),
                    rs.getInt("year"),
                    rs.getInt("semester"),
                    rs.getString("day"),
                    rs.getTime("start_time"),
                    rs.getTime("end_time"),
                    rs.getInt("subject_id"),
                    rs.getInt("faculty_id"),
                    rs.getString("room_no"),
                    rs.getString("course_title"),
                    rs.getString("faculty_name")
                );
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Method to get timetable for a specific day (New)
    public List<Timetable> getTimetableForDay(int facultyId, String dayOfWeek) {
        List<Timetable> timetableList = new ArrayList<>();
        String query = "SELECT t.*, s.course_title, f.faculty_name " +
                       "FROM timetable t " +
                       "JOIN subjects s ON t.subject_id = s.subject_id " +
                       "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                       "WHERE t.faculty_id = ? AND t.day = ? " +
                       "ORDER BY t.start_time";

        try (PreparedStatement stmt = connection.prepareStatement(query)) {
            stmt.setInt(1, facultyId);
            stmt.setString(2, dayOfWeek);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Timetable timetable = new Timetable(
                        rs.getInt("timetable_id"),
                        rs.getInt("dept_id"),
                        rs.getString("batch"),
                        rs.getInt("year"),
                        rs.getInt("semester"),
                        rs.getString("day"),
                        rs.getTime("start_time"),
                        rs.getTime("end_time"),
                        rs.getInt("subject_id"),
                        rs.getInt("faculty_id"),
                        rs.getString("room_no"),
                        rs.getString("course_title"),
                        rs.getString("faculty_name")
                    );
                    timetableList.add(timetable);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetableList;
    }

    // Method to get department name by ID (New)
    public String getDeptNameById(int deptId) {
        String deptName = "";
        String query = "SELECT dept_name FROM departments WHERE dept_id = ?";

        try (PreparedStatement ps = connection.prepareStatement(query)) {
            ps.setInt(1, deptId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    deptName = rs.getString("dept_name");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return deptName;
    }

    // Method to delete a timetable (New)
    public boolean deleteTimetable(int timetableId) {
        boolean success = false;
        String sql = "DELETE FROM timetable WHERE timetable_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, timetableId);
            int rows = ps.executeUpdate();
            success = (rows > 0);

        } catch (Exception e) {
            System.out.println("Error deleting timetable ID " + timetableId + ": " + e.getMessage());
            e.printStackTrace(); // shows the full stack trace in your console/log
        }

        return success;
    }

    public String deleteTimetableWithReason(int timetableId) {
        String result = "success";
        String deleteAttendanceSql = "DELETE FROM attendance WHERE timetable_id = ?";
        String deleteTimetableSql = "DELETE FROM timetable WHERE timetable_id = ?";

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false); // Start transaction

            try (PreparedStatement psAttend = conn.prepareStatement(deleteAttendanceSql)) {
                psAttend.setInt(1, timetableId);
                psAttend.executeUpdate();  // Delete attendance rows
            }

            try (PreparedStatement psTimetable = conn.prepareStatement(deleteTimetableSql)) {
                psTimetable.setInt(1, timetableId);
                int affectedRows = psTimetable.executeUpdate();  // Delete timetable row

                if (affectedRows == 0) {
                    conn.rollback();
                    return "No timetable record found with id: " + timetableId;
                }
            }

            conn.commit(); // Commit transaction
        } catch (Exception e) {
            e.printStackTrace();
            result = "Failed to delete timetable: " + e.getMessage();
        }

        return result;
    }
    public List<Timetable> getTimetableByDepartment(int deptId) {
        List<Timetable> list = new ArrayList<>();
        String sql = "SELECT t.*, s.course_title, f.faculty_name " +
                     "FROM timetable t " +
                     "JOIN Subjects s ON t.subject_id = s.subject_id " +
                     "JOIN Faculty f ON t.faculty_id = f.faculty_id " +
                     "WHERE t.dept_id = ? " +
                     "ORDER BY FIELD(t.day, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'), start_time";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Timetable t = new Timetable();
                t.setDay(rs.getString("day"));
                t.setStartTime(rs.getTime("start_time"));
                t.setEndTime(rs.getTime("end_time"));
                t.setCourseTitle(rs.getString("course_title"));
                t.setFacultyName(rs.getString("faculty_name"));
                t.setRoomNo(rs.getString("room_no"));
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // 1. Get Departments
    public List<Department> getDepartments() throws SQLException {
        List<Department> list = new ArrayList<>();
        String sql = "SELECT * FROM department";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(new Department(
                    rs.getInt("dept_id"),
                    rs.getString("dept_name")
                ));
            }
        }

        return list;
    }

    // 2. Get Batches
    public List<String> getBatches(int deptId) throws SQLException {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT batch FROM student WHERE dept_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(rs.getString("batch"));
            }
        }

        return list;
    }

    // 3. Get Years
    public List<Integer> getYears(int deptId) throws SQLException {
        List<Integer> list = new ArrayList<>();
        String sql = "SELECT DISTINCT year FROM student WHERE dept_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(rs.getInt("year"));
            }
        }

        return list;
    }

    // 4. Get Semesters
    public List<Integer> getSemesters(int deptId) throws SQLException {
        List<Integer> list = new ArrayList<>();
        String sql = "SELECT DISTINCT semester FROM student WHERE dept_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(rs.getInt("semester"));
            }
        }

        return list;
    }

    // 5. Get Subjects
    public List<Subject> getSubjects(int deptId) throws SQLException {
        List<Subject> list = new ArrayList<>();
        String sql = "SELECT * FROM subject WHERE dept_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(new Subject(
                    rs.getInt("subject_id"),
                    rs.getString("course_code"),
                    rs.getString("course_title"),
                    rs.getInt("dept_id")
                ));
            }
        }

        return list;
    }

    // 6. Get Faculty
    public List<Faculty> getFaculty(int deptId) throws SQLException {
        List<Faculty> list = new ArrayList<>();
        String sql = "SELECT * FROM faculty WHERE dept_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(new Faculty(
                    rs.getInt("faculty_id"),
                    rs.getString("faculty_name"),
                    rs.getString("email"),
                    rs.getString("password"),
                    rs.getString("role"),
                    rs.getInt("dept_id")
                ));
            }
        }

        return list;
    }
    public boolean isSlotConflict(Timetable timetable) throws SQLException {
        boolean conflict = false;
        String sql = "SELECT COUNT(*) FROM timetable WHERE day = ? AND ((start_time < ? AND end_time > ?) OR (start_time < ? AND end_time > ?)) AND (faculty_id = ? OR room_no = ?)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, timetable.getDay());
            stmt.setTime(2, timetable.getEndTime());
            stmt.setTime(3, timetable.getStartTime());
            stmt.setTime(4, timetable.getEndTime());
            stmt.setTime(5, timetable.getStartTime());
            stmt.setInt(6, timetable.getFacultyId());
            stmt.setString(7, timetable.getRoomNo());

            ResultSet rs = stmt.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                conflict = true;
            }
        }
        return conflict;
    }
    public boolean isSlotConflictForInsert(Timetable t) {
        String sql = "SELECT * FROM timetable WHERE day=? AND start_time=? AND end_time=? " +
                     "AND (faculty_id=? OR room_no=?) AND dept_id=? AND batch=? AND year=? AND semester=?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, t.getDay());
            ps.setTime(2, t.getStartTime());
            ps.setTime(3, t.getEndTime());
            ps.setInt(4, t.getFacultyId());
            ps.setString(5, t.getRoomNo());
            ps.setInt(6, t.getDeptId());
            ps.setString(7, t.getBatch());
            ps.setInt(8, t.getYear());       // Fixed to match int type
            ps.setInt(9, t.getSemester());   // Fixed to match int type

            ResultSet rs = ps.executeQuery();
            return rs.next(); // true if conflict exists

        } catch (Exception e) {
            e.printStackTrace();
            return true; // Assume conflict if error occurs
        }
    }

    public List<Timetable> getTodaysTimetableForFaculty(int facultyId) {
        List<Timetable> list = new ArrayList<>();
        String sql = "SELECT t.*, s.course_title, f.faculty_name " +
                     "FROM timetable t " +
                     "JOIN subjects s ON t.subject_id = s.subject_id " +
                     "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                     "WHERE t.faculty_id = ? AND t.day = ? " +
                     "ORDER BY t.start_time";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            String today = new java.text.SimpleDateFormat("EEEE").format(new java.util.Date());
            stmt.setInt(1, facultyId);
            stmt.setString(2, today);

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable();
                t.setTimetableId(rs.getInt("timetable_id"));
                t.setDeptId(rs.getInt("dept_id"));
                t.setBatch(rs.getString("batch"));
                t.setYear(rs.getInt("year"));
                t.setSemester(rs.getInt("semester"));
                t.setDay(rs.getString("day"));
                t.setStartTime(rs.getTime("start_time"));
                t.setEndTime(rs.getTime("end_time"));
                t.setSubjectId(rs.getInt("subject_id"));
                t.setFacultyId(rs.getInt("faculty_id"));
                t.setRoomNo(rs.getString("room_no"));
                t.setCourseTitle(rs.getString("course_title"));
                t.setFacultyName(rs.getString("faculty_name"));

                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    public Map<String, List<Timetable>> getWeeklyTimetableForFaculty(int facultyId) {
        Map<String, List<Timetable>> map = new LinkedHashMap<>();
        String sql = "SELECT t.*, s.course_title, f.faculty_name " +
                     "FROM timetable t " +
                     "JOIN subjects s ON t.subject_id = s.subject_id " +
                     "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                     "WHERE t.faculty_id = ? " +
                     "ORDER BY FIELD(t.day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'), t.start_time";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, facultyId);
            ResultSet rs = stmt.executeQuery();

            while (rs.next()) {
                String day = rs.getString("day");

                Timetable t = new Timetable();
                t.setTimetableId(rs.getInt("timetable_id"));
                t.setDeptId(rs.getInt("dept_id"));
                t.setBatch(rs.getString("batch"));
                t.setYear(rs.getInt("year"));
                t.setSemester(rs.getInt("semester"));
                t.setDay(day);
                t.setStartTime(rs.getTime("start_time"));
                t.setEndTime(rs.getTime("end_time"));
                t.setSubjectId(rs.getInt("subject_id"));
                t.setFacultyId(rs.getInt("faculty_id"));
                t.setRoomNo(rs.getString("room_no"));
                t.setCourseTitle(rs.getString("course_title"));
                t.setFacultyName(rs.getString("faculty_name"));

                map.computeIfAbsent(day, k -> new ArrayList<>()).add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }


    public List<Timetable> getTimetableForStudent(int deptId, String batch, int year, int semester) {
        List<Timetable> timetableList = new ArrayList<>();

        String sql = "SELECT t.*, s.course_title, f.faculty_name " +
                     "FROM timetable t " +
                     "JOIN subjects s ON t.subject_id = s.subject_id " +
                     "JOIN faculty f ON t.faculty_id = f.faculty_id " +
                     "WHERE t.dept_id = ? AND t.batch = ? AND t.year = ? AND t.semester = ? " +
                     "ORDER BY FIELD(t.day, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'), t.start_time";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, deptId);
            stmt.setString(2, batch);
            stmt.setInt(3, year);
            stmt.setInt(4, semester);

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable();
                t.setTimetableId(rs.getInt("timetable_id")); // Or t.setId(...) based on your model
                t.setDeptId(rs.getInt("dept_id"));
                t.setBatch(rs.getString("batch"));
                t.setYear(rs.getInt("year"));
                t.setSemester(rs.getInt("semester"));
                t.setDay(rs.getString("day"));
                t.setStartTime(rs.getTime("start_time"));
                t.setEndTime(rs.getTime("end_time"));
                t.setSubjectId(rs.getInt("subject_id"));
                t.setFacultyId(rs.getInt("faculty_id"));
                t.setRoomNo(rs.getString("room_no")); // Or setRoom(...) based on your model
                t.setCourseTitle(rs.getString("course_title"));
                t.setFacultyName(rs.getString("faculty_name"));

                timetableList.add(t);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return timetableList;
    }


    // Utility to get a fresh connection
    private Connection getConnection() throws SQLException {
        return DBUtil.getConnection();
    }
}