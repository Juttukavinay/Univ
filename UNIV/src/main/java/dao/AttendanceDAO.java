package dao;

import model.Attendance;
import util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class AttendanceDAO {

	public static boolean isAttendanceTaken(int timetableId, Date date) {
	    boolean isTaken = false;
	    String query = "select count(*) from attendance where timetable_id = ? and date = ?";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement stmt = conn.prepareStatement(query)) {

	        stmt.setInt(1, timetableId);
	        stmt.setDate(2, new java.sql.Date(date.getTime()));

	        ResultSet rs = stmt.executeQuery();
	        if (rs.next() && rs.getInt(1) > 0) {
	            isTaken = true;
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return isTaken;
	}

	public static void markAttendance(int timetableId, int studentId, String status, int facultyId, Date date) {
	    String query = "insert into attendance (timetable_id, student_id, date, status, marked_by) values (?, ?, ?, ?, ?)";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement stmt = conn.prepareStatement(query)) {

	        stmt.setInt(1, timetableId);
	        stmt.setInt(2, studentId);
	        stmt.setDate(3, new java.sql.Date(date.getTime()));
	        stmt.setString(4, status);
	        stmt.setInt(5, facultyId);

	        stmt.executeUpdate();
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	}


	public static List<Attendance> getAttendanceByTimetableAndDate(int timetableId, Date date) {
	    List<Attendance> list = new ArrayList<>();

	    String sql = "select a.*, s.student_name, s.roll_no, t.batch, sub.course_title " +
	                 "from attendance a " +
	                 "join students s on a.student_id = s.student_id " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join subjects sub on t.subject_id = sub.subject_id " +
	                 "where a.timetable_id = ? and a.date = ?";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, timetableId);
	        ps.setDate(2, new java.sql.Date(date.getTime()));

	        ResultSet rs = ps.executeQuery();
	        while (rs.next()) {
	            Attendance a = new Attendance();
	            a.setAttendanceId(rs.getInt("attendance_id"));
	            a.setTimetableId(rs.getInt("timetable_id"));
	            a.setStudentId(rs.getInt("student_id"));
	            a.setDate(rs.getDate("date"));
	            a.setStatus(rs.getString("status"));
	            a.setMarkedBy(rs.getInt("marked_by"));
	            a.setMarkedAt(rs.getTimestamp("marked_at"));
	            a.setStudentName(rs.getString("student_name"));
	            a.setRollNo(rs.getString("roll_no"));
	            a.setBatch(rs.getString("batch"));
	            a.setSubjectName(rs.getString("course_title"));
	            list.add(a);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }

	    return list;
	}


	public static List<Attendance> getAttendanceByStudentId(int studentId) {
	    List<Attendance> list = new ArrayList<>();
	    String sql = "select a.attendance_id, a.timetable_id, a.student_id, a.date, a.status, a.marked_by, a.marked_at, " +
	                 "t.start_time, t.end_time, s.course_title as subject_name, f.faculty_name " +
	                 "from attendance a " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join subjects s on t.subject_id = s.subject_id " +
	                 "join faculty f on t.faculty_id = f.faculty_id " +
	                 "where a.student_id = ? " +
	                 "order by a.date desc, t.start_time";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, studentId);
	        ResultSet rs = ps.executeQuery();
	        while (rs.next()) {
	            Attendance a = new Attendance();
	            a.setAttendanceId(rs.getInt("attendance_id"));
	            a.setTimetableId(rs.getInt("timetable_id"));
	            a.setStudentId(rs.getInt("student_id"));
	            a.setDate(rs.getDate("date"));
	            a.setStatus(rs.getString("status"));
	            a.setMarkedBy(rs.getInt("marked_by"));
	            a.setMarkedAt(rs.getTimestamp("marked_at"));
	            a.setStartTime(rs.getTime("start_time"));
	            a.setEndTime(rs.getTime("end_time"));
	            a.setSubjectName(rs.getString("subject_name"));
	            a.setFacultyName(rs.getString("faculty_name"));
	            list.add(a);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return list;
	}


    // Other methods go here (as in your original full file)
    // You can paste the rest of the methods directly after this



    // --- Admin View Summaries (Overall, no department filter) ---

    /**
     * Retrieves a summary of all attendance records, grouped by department, batch, semester, and date.
     * This is intended for an **Admin** view to see overall batch attendance.
     * @return A list of Attendance objects summarizing batch attendance across all departments.
     * @throws SQLException If a database access error occurs.
     */
	public static List<Attendance> getBatchWiseSummaryAll() throws SQLException {
	    List<Attendance> list = new ArrayList<>();
	    String sql = "select d.dept_name, t.batch, t.semester, a.date, " +
	                 "sum(case when a.status = 'Present' then 1 else 0 end) as total_present, " +
	                 "sum(case when a.status = 'Absent' then 1 else 0 end) as total_absent " +
	                 "from attendance a " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join departments d on t.dept_id = d.dept_id " +
	                 "group by d.dept_name, t.batch, t.semester, a.date " +
	                 "order by d.dept_name, t.batch, a.date";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ResultSet rs = ps.executeQuery()) {

	        while (rs.next()) {
	            Attendance a = new Attendance();
	            a.setDeptName(rs.getString("dept_name"));
	            a.setBatch(rs.getString("batch"));
	            a.setSemester(rs.getInt("semester"));
	            a.setDate(rs.getDate("date"));
	            a.setTotalPresent(rs.getInt("total_present"));
	            a.setTotalAbsent(rs.getInt("total_absent"));
	            list.add(a);
	        }
	    } catch (SQLException e) {
	        System.err.println("SQL Error getting batch-wise summary (all): " + e.getMessage());
	        throw e;
	    }
	    return list;
	}

    /**
     * Retrieves a summary of all attendance records, grouped by department, faculty, subject, and date.
     * This is intended for an **Admin** view to see overall faculty attendance.
     * @return A list of Attendance objects summarizing faculty attendance across all departments.
     * @throws SQLException If a database access error occurs.
     */
	public static List<Attendance> getFacultyWiseSummaryAll() throws SQLException {
	    List<Attendance> list = new ArrayList<>();
	    String sql = "select d.dept_name, f.faculty_name, s.course_title as subject_name, a.date, " +
	                 "sum(case when a.status = 'Present' then 1 else 0 end) as total_present, " +
	                 "sum(case when a.status = 'Absent' then 1 else 0 end) as total_absent " +
	                 "from attendance a " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join faculty f on t.faculty_id = f.faculty_id " +
	                 "join subjects s on t.subject_id = s.subject_id " +
	                 "join departments d on t.dept_id = d.dept_id " +
	                 "group by d.dept_name, f.faculty_name, s.course_title, a.date " +
	                 "order by d.dept_name, f.faculty_name, a.date";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ResultSet rs = ps.executeQuery()) {

	        while (rs.next()) {
	            Attendance a = new Attendance();
	            a.setDeptName(rs.getString("dept_name"));
	            a.setFacultyName(rs.getString("faculty_name"));
	            a.setSubjectName(rs.getString("subject_name"));
	            a.setDate(rs.getDate("date"));
	            a.setTotalPresent(rs.getInt("total_present"));
	            a.setTotalAbsent(rs.getInt("total_absent"));
	            list.add(a);
	        }
	    } catch (SQLException e) {
	        System.err.println("SQL Error getting faculty-wise summary (all): " + e.getMessage());
	        throw e;
	    }
	    return list;
	}

    /**
     * Retrieves a summary of all attendance records, grouped by department, subject, and date.
     * This is intended for an **Admin** view to see overall subject attendance.
     * @return A list of Attendance objects summarizing subject attendance across all departments.
     * @throws SQLException If a database access error occurs.
     */
	public static List<Attendance> getSubjectWiseSummaryAll() throws SQLException {
	    List<Attendance> list = new ArrayList<>();
	    String sql = "select d.dept_name, s.course_title as subject_name, a.date, " +
	                 "sum(case when a.status = 'Present' then 1 else 0 end) as total_present, " +
	                 "sum(case when a.status = 'Absent' then 1 else 0 end) as total_absent " +
	                 "from attendance a " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join subjects s on t.subject_id = s.subject_id " +
	                 "join departments d on t.dept_id = d.dept_id " +
	                 "group by d.dept_name, s.course_title, a.date " +
	                 "order by d.dept_name, s.course_title, a.date";

	    try (Connection conn = DBUtil.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ResultSet rs = ps.executeQuery()) {

	        while (rs.next()) {
	            Attendance a = new Attendance();
	            a.setDeptName(rs.getString("dept_name"));
	            a.setSubjectName(rs.getString("subject_name"));
	            a.setDate(rs.getDate("date"));
	            a.setTotalPresent(rs.getInt("total_present"));
	            a.setTotalAbsent(rs.getInt("total_absent"));
	            list.add(a);
	        }
	    } catch (SQLException e) {
	        System.err.println("SQL Error getting subject-wise summary (all): " + e.getMessage());
	        throw e;
	    }
	    return list;
	}


    /**
     * Retrieves all detailed attendance records (individual class instances), typically for Admin view.
     * This combines information from timetable, subjects, and faculty.
     * @return A list of Attendance objects with detailed class attendance info.
     * @throws SQLException If a database access error occurs.
     */
	public static List<Attendance> getAllDetailedAttendances() throws SQLException {
	    List<Attendance> list = new ArrayList<>();
	    String sql = "select t.timetable_id, t.dept_id, d.dept_name, t.batch, s.course_title as subject_name, f.faculty_name, " +
	                 "a.date, t.start_time, t.end_time, count(a.student_id) as total_students_marked, " +
	                 "sum(case when a.status = 'Present' then 1 else 0 end) as total_present " +
	                 "from attendance a " +
	                 "join timetable t on a.timetable_id = t.timetable_id " +
	                 "join subjects s on t.subject_id = s.subject_id " +
	                 "join faculty f on t.faculty_id = f.faculty_id " +
	                 "join departments d on t.dept_id = d.dept_id " +
	                 "group by t.timetable_id, t.dept_id, d.dept_name, t.batch, s.course_title, f.faculty_name, a.date, t.start_time, t.end_time " +
	                 "order by a.date desc, t.start_time";

	    try (Connection con = DBUtil.getConnection();
	         PreparedStatement ps = con.prepareStatement(sql);
	         ResultSet rs = ps.executeQuery()) {

	        while (rs.next()) {
	            Attendance attendance = new Attendance();
	            attendance.setTimetableId(rs.getInt("timetable_id"));
	            attendance.setDeptId(rs.getInt("dept_id"));
	            attendance.setDeptName(rs.getString("dept_name"));
	            attendance.setBatch(rs.getString("batch"));
	            attendance.setSubjectName(rs.getString("subject_name"));
	            attendance.setFacultyName(rs.getString("faculty_name"));
	            attendance.setDate(rs.getDate("date"));
	            attendance.setStartTime(rs.getTime("start_time"));
	            attendance.setEndTime(rs.getTime("end_time"));
	            attendance.setTotalStudents(rs.getInt("total_students_marked"));
	            attendance.setTotalPresent(rs.getInt("total_present"));
	            list.add(attendance);
	        }
	    } catch (SQLException e) {
	        System.err.println("SQL Error getting all detailed attendances: " + e.getMessage());
	        throw e;
	    }
	    return list;
	}



    // --- HOD View Summaries (Department Filtered) ---

    /**
     * Retrieves batch-wise attendance summary for a specific department.
     * This is intended for an **HOD** view to see attendance within their department.
     * @param deptId The ID of the department to filter by.
     * @return A list of Attendance objects summarizing batch attendance for the specified department.
     * @throws SQLException If a database access error occurs.
     */
    public static List<Attendance> getBatchWiseSummaryByDept(int deptId) throws SQLException {
        List<Attendance> list = new ArrayList<>();
        String sql = "SELECT t.batch, t.semester, " +
                     "SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS total_present, " +
                     "SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS total_absent " +
                     "FROM Attendance a " +
                     "JOIN Timetable t ON a.timetable_id = t.timetable_id " +
                     "WHERE t.dept_id = ? " + // Filter by department
                     "GROUP BY t.batch, t.semester " +
                     "ORDER BY t.batch, t.semester";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId); // Set the department ID parameter
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Attendance a = new Attendance();
                    a.setBatch(rs.getString("batch"));
                    a.setSemester(rs.getInt("semester"));
                    a.setTotalPresent(rs.getInt("total_present"));
                    a.setTotalAbsent(rs.getInt("total_absent"));
                    list.add(a);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error getting batch-wise summary by department: " + e.getMessage());
            throw e;
        }
        return list;
    }

    /**
     * Retrieves subject-wise attendance summary for a specific department.
     * This is intended for an **HOD** view to see attendance within their department.
     * @param deptId The ID of the department to filter by.
     * @return A list of Attendance objects summarizing subject attendance for the specified department.
     * @throws SQLException If a database access error occurs.
     */
    public static List<Attendance> getSubjectWiseSummaryByDept(int deptId) throws SQLException {
        List<Attendance> list = new ArrayList<>();
        String sql = "select s.course_title as subject_name, " +
                     "sum(case when a.status = 'Present' then 1 else 0 end) as total_present, " +
                     "sum(case when a.status = 'Absent' then 1 else 0 end) as total_absent " +
                     "from attendance a " +
                     "join timetable t on a.timetable_id = t.timetable_id " +
                     "join subjects s on t.subject_id = s.subject_id " +
                     "where t.dept_id = ? " +
                     "group by s.course_title " +
                     "order by s.course_title";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId); // Set the department ID parameter
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Attendance a = new Attendance();
                    a.setSubjectName(rs.getString("subject_name"));
                    a.setTotalPresent(rs.getInt("total_present"));
                    a.setTotalAbsent(rs.getInt("total_absent"));
                    list.add(a);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error getting subject-wise summary by department: " + e.getMessage());
            throw e;
        }
        return list;
    }


    /**
     * Retrieves faculty-wise attendance summary for a specific department.
     * This is intended for an **HOD** view to see attendance within their department.
     * @param deptId The ID of the department to filter by.
     * @return A list of Attendance objects summarizing faculty attendance for the specified department.
     * @throws SQLException If a database access error occurs.
     */
    public static List<Attendance> getFacultyWiseSummaryByDept(int deptId) throws SQLException {
        List<Attendance> list = new ArrayList<>();
        String sql = "select f.faculty_name, " +
                     "sum(case when a.status = 'Present' then 1 else 0 end) as total_present, " +
                     "sum(case when a.status = 'Absent' then 1 else 0 end) as total_absent " +
                     "from attendance a " +
                     "join timetable t on a.timetable_id = t.timetable_id " +
                     "join faculty f on t.faculty_id = f.faculty_id " +
                     "where t.dept_id = ? " +
                     "group by f.faculty_name " +
                     "order by f.faculty_name";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, deptId); // Set the department ID parameter
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Attendance a = new Attendance();
                    a.setFacultyName(rs.getString("faculty_name"));
                    a.setTotalPresent(rs.getInt("total_present"));
                    a.setTotalAbsent(rs.getInt("total_absent"));
                    list.add(a);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error getting faculty-wise summary by department: " + e.getMessage());
            throw e;
        }
        return list;
    }

    /**
     * Retrieves detailed attendance records for a specific department (HOD view).
     * @param deptId The ID of the department.
     * @return A list of Attendance objects with detailed class attendance info for the specified department.
     * @throws SQLException If a database access error occurs.
     */
    public static List<Attendance> getDetailedAttendancesByDept(int deptId) throws SQLException {
        List<Attendance> list = new ArrayList<>();
        String sql = "select t.timetable_id, t.dept_id, d.dept_name, t.batch, s.course_title as subject_name, f.faculty_name, " +
                     "a.date, t.start_time, t.end_time, count(a.student_id) as total_students_marked, " +
                     "sum(case when a.status = 'present' then 1 else 0 end) as total_present " +
                     "from attendance a " +
                     "join timetable t on a.timetable_id = t.timetable_id " +
                     "join subjects s on t.subject_id = s.subject_id " +
                     "join faculty f on t.faculty_id = f.faculty_id " +
                     "join departments d on t.dept_id = d.dept_id " +
                     "where t.dept_id = ? " +
                     "group by t.timetable_id, t.dept_id, d.dept_name, t.batch, s.course_title, f.faculty_name, a.date, t.start_time, t.end_time " +
                     "order by a.date desc, t.start_time";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, deptId); // Set the department ID parameter
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Attendance attendance = new Attendance();
                    attendance.setTimetableId(rs.getInt("timetable_id"));
                    attendance.setDeptId(rs.getInt("dept_id"));
                    attendance.setDeptName(rs.getString("dept_name"));
                    attendance.setBatch(rs.getString("batch"));
                    attendance.setSubjectName(rs.getString("subject_name"));
                    attendance.setFacultyName(rs.getString("faculty_name"));
                    attendance.setDate(rs.getDate("date"));
                    attendance.setStartTime(rs.getTime("start_time"));
                    attendance.setEndTime(rs.getTime("end_time"));
                    attendance.setTotalStudents(rs.getInt("total_students_marked"));
                    attendance.setTotalPresent(rs.getInt("total_present"));
                    list.add(attendance);
                }
            }
        } catch (SQLException e) {
            System.err.println("sql error getting detailed attendances by department: " + e.getMessage());
            throw e;
        }
        return list;
    }

    public List<Attendance> getAttendanceMarkedByFaculty(int facultyId) {
        List<Attendance> list = new ArrayList<>();
        String sql = "select a.date, t.batch, s.course_title as subject_name, " +
                     "count(*) as total_students, " +
                     "sum(case when a.status = 'present' then 1 else 0 end) as present_count " +
                     "from attendance a " +
                     "join timetable t on a.timetable_id = t.timetable_id " +
                     "join subjects s on t.subject_id = s.subject_id " +
                     "where a.marked_by = ? " +
                     "group by a.date, t.batch, s.course_title " +
                     "order by a.date desc";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, facultyId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Attendance attendance = new Attendance();
                attendance.setDate(rs.getDate("date"));
                attendance.setBatch(rs.getString("batch"));
                attendance.setSubjectName(rs.getString("subject_name"));
                attendance.setTotalStudents(rs.getInt("total_students"));
                attendance.setPresentCount(rs.getInt("present_count"));
                list.add(attendance);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }



}