package controller;

import dao.AttendanceDAO;
import model.Attendance;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/ViewMarkedAttendanceServlet")
public class ViewMarkedAttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get the faculty object from session
        Faculty faculty = (Faculty) request.getSession().getAttribute("user");

        // Redirect to login if user is not logged in
        if (faculty == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Get faculty ID
        int facultyId = faculty.getFacultyId();
        String facultyName = faculty.getName();

        System.out.println("Faculty ID: " + facultyId + " | Name: " + facultyName);

        // Fetch attendance records marked by this faculty
        AttendanceDAO dao = new AttendanceDAO();
        List<Attendance> attendanceList = dao.getAttendanceMarkedByFaculty(facultyId);

        // Debug: Check how many attendance records were retrieved
        System.out.println("Attendance records retrieved: " + (attendanceList != null ? attendanceList.size() : 0));

        // Set attributes for use in JSP
        request.setAttribute("facultyName", facultyName);
        request.setAttribute("attendanceList", attendanceList);

        // Forward to JSP
        request.getRequestDispatcher("viewFacultyAttendance.jsp").forward(request, response);
    }

    // Optional POST support (just call doGet)
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
