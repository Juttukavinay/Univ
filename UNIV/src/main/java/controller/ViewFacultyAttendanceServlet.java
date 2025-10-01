package controller;

import dao.AttendanceDAO;
import model.Attendance;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/viewFacultyAttendance")
public class ViewFacultyAttendanceServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Faculty faculty = (Faculty) session.getAttribute("user");

        if (faculty == null) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        int facultyId = faculty.getFacultyId();

        try {
            AttendanceDAO attendanceDAO = new AttendanceDAO();
            List<Attendance> records = attendanceDAO.getAttendanceMarkedByFaculty(facultyId);

            request.setAttribute("records", records);
            request.getRequestDispatcher("viewFacultyAttendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading attendance records: " + e.getMessage());
            request.getRequestDispatcher("viewFacultyAttendance.jsp").forward(request, response);
        }
    }
}
