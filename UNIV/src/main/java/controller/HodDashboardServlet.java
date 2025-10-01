package controller;

import dao.FacultyDAO;
import dao.TimetableDAO;
import dao.DepartmentDAO; // ✅ Needed for dept name
import model.Faculty;
import model.Timetable;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/hodDashboard")
public class HodDashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp?error=session");
            return;
        }

        Faculty hod = (Faculty) session.getAttribute("user");

        // ✅ Load HOD's timetable
        TimetableDAO timetableDAO = new TimetableDAO();
        List<Timetable> todaysClasses = timetableDAO.getTodaysTimetableForFaculty(hod.getFacultyId());
        Map<String, List<Timetable>> weeklyTimetable = timetableDAO.getWeeklyTimetableForFaculty(hod.getFacultyId());

        // ✅ Load department name using DepartmentDAO
        String deptName = DepartmentDAO.getDeptNameById(hod.getDeptId());

        // ✅ Set attributes for JSP
        request.setAttribute("hodName", hod.getFacultyName());
        request.setAttribute("deptName", deptName);
        request.setAttribute("todaysClasses", todaysClasses);
        request.setAttribute("weeklyTimetable", weeklyTimetable);

        // ✅ Forward to JSP
        request.getRequestDispatcher("hodDashboard.jsp").forward(request, response);
    }
}
