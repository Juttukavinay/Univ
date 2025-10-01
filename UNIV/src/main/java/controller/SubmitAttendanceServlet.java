package controller;

import dao.AttendanceDAO;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;

@WebServlet("/SubmitAttendanceServlet")
public class SubmitAttendanceServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Faculty user = (session != null) ? (Faculty) session.getAttribute("user") : null;

        if (user == null || (!"Faculty".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        try {
            int timetableId = Integer.parseInt(request.getParameter("timetableId"));
            Date currentDate = new Date(System.currentTimeMillis());

            for (String param : request.getParameterMap().keySet()) {
                if (param.startsWith("attendance_")) {
                    int studentId = Integer.parseInt(param.substring("attendance_".length()));
                    String status = request.getParameter(param);
                    AttendanceDAO.markAttendance(timetableId, studentId, status, user.getFacultyId(), currentDate);
                }
            }

            // ✅ Redirect to role-specific dashboard after success
            if ("HOD".equals(user.getRole())) {
                response.sendRedirect("hodDashboard?status=attendanceSuccess");
            } else {
                response.sendRedirect("facultyDashboard?status=attendanceSuccess");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp?msg=Attendance+submission+failed");
        }
    }
}
