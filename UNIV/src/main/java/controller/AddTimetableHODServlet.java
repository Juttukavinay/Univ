package controller;

import model.Faculty;
import util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.*;

@WebServlet("/AddTimetableHODServlet")
public class AddTimetableHODServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Faculty hod = (Faculty) request.getSession().getAttribute("user");
        if (hod == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int deptId = hod.getDeptId();
        String batch = request.getParameter("batch");
        String day = request.getParameter("day");
        String startTime = request.getParameter("startTime");
        String endTime = request.getParameter("endTime");
        String roomNo = request.getParameter("roomNo");

        String statusMsg;
        String statusColor;

        try {
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));
            int subjectId = Integer.parseInt(request.getParameter("subject"));
            int facultyId = Integer.parseInt(request.getParameter("faculty"));

            try (Connection conn = DBUtil.getConnection()) {
                String conflictQuery = "SELECT COUNT(*) FROM timetable WHERE dept_id = ? AND day = ? " +
                        "AND ((start_time < ? AND end_time > ?) OR (start_time < ? AND end_time > ?)) " +
                        "AND (faculty_id = ? OR room_no = ?)";

                try (PreparedStatement ps = conn.prepareStatement(conflictQuery)) {
                    ps.setInt(1, deptId);
                    ps.setString(2, day);
                    ps.setString(3, endTime);
                    ps.setString(4, startTime);
                    ps.setString(5, endTime);
                    ps.setString(6, startTime);
                    ps.setInt(7, facultyId);
                    ps.setString(8, roomNo);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            statusMsg = "⚠ Conflict: Faculty or room already booked for that slot.";
                            statusColor = "red";
                        } else {
                            String insertSQL = "INSERT INTO timetable (dept_id, batch, year, semester, subject_id, faculty_id, day, start_time, end_time, room_no) " +
                                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                            try (PreparedStatement insertPs = conn.prepareStatement(insertSQL)) {
                                insertPs.setInt(1, deptId);
                                insertPs.setString(2, batch);
                                insertPs.setInt(3, year);
                                insertPs.setInt(4, semester);
                                insertPs.setInt(5, subjectId);
                                insertPs.setInt(6, facultyId);
                                insertPs.setString(7, day);
                                insertPs.setString(8, startTime);
                                insertPs.setString(9, endTime);
                                insertPs.setString(10, roomNo);

                                int rowsInserted = insertPs.executeUpdate();
                                if (rowsInserted > 0) {
                                    statusMsg = "✅ Timetable entry added successfully.";
                                    statusColor = "green";
                                } else {
                                    statusMsg = "❌ Insertion failed.";
                                    statusColor = "red";
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            statusMsg = "❌ Error: " + e.getMessage();
            statusColor = "red";
        }

        response.sendRedirect("addTimetableHOD.jsp?msg=" + URLEncoder.encode(statusMsg, "UTF-8") + "&color=" + statusColor);
    }
}
