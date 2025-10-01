package controller;

import model.Timetable;
import model.Student;
import model.Faculty;
import model.Attendance;
import dao.AttendanceDAO;
import dao.StudentDAO;
import dao.TimetableDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.Date;
import java.util.List;

@WebServlet("/MarkAttendanceServlet")
public class MarkAttendanceServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Faculty user = (Faculty) request.getSession().getAttribute("user");
        if (user == null || (!"Faculty".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        try {
            int timetableId = Integer.parseInt(request.getParameter("timetableId"));

            // Get timetable entry
            Timetable timetable = new TimetableDAO().getTimetableById(timetableId);
            if (timetable == null) {
                response.sendRedirect("hodDashboard?error=TimetableNotFound");
                return;
            }

            // Check if attendance already marked for today
            Date currentDate = new Date();
            boolean isAttendanceTaken = AttendanceDAO.isAttendanceTaken(timetableId, currentDate);
            if (isAttendanceTaken) {
                List<Attendance> attendanceList = AttendanceDAO.getAttendanceByTimetableAndDate(timetableId, currentDate);
                request.setAttribute("attendanceList", attendanceList);
                request.setAttribute("timetable", timetable);
                request.getRequestDispatcher("viewAttendance.jsp").forward(request, response);
                return;
            }

            // Fetch students from that batch and department
            List<Student> students = StudentDAO.getStudentsByBatch(timetable.getBatch(), timetable.getDeptId());

            // Send to attendance page
            request.setAttribute("students", students);
            request.setAttribute("timetableId", timetableId);
            request.getRequestDispatcher("takeAttendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("hodDashboard?error=InternalError");
        }
    }
}
