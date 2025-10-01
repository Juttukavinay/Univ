package controller;

import dao.FacultyDAO;
import dao.TimetableDAO;
import model.Faculty;
import model.Timetable;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.*;

@WebServlet("/facultyDashboard")
public class FacultyDashboardServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp?error=session");
            return;
        }

        Faculty faculty = (Faculty) session.getAttribute("user");

        if (!"Faculty".equals(faculty.getRole())) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        LocalDate today = LocalDate.now();
        DayOfWeek dayOfWeek = today.getDayOfWeek();

        TimetableDAO timetableDAO = new TimetableDAO();
        List<Timetable> todayTimetable = timetableDAO.getTimetableForDay(faculty.getFacultyId(), dayOfWeek.name());
        if (todayTimetable == null) todayTimetable = List.of();

        List<Timetable> weeklyTimetable = timetableDAO.getTimetableForFaculty(faculty.getFacultyId());

        // ✅ NEW: Convert weekly timetable to day -> slot -> Timetable map
        Map<String, Map<String, Timetable>> weeklyGrid = new LinkedHashMap<>();
        for (String day : List.of("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")) {
            weeklyGrid.put(day, new TreeMap<>()); // TreeMap keeps time sorted
        }

        for (Timetable t : weeklyTimetable) {
            String slot = t.getStartTime() + " - " + t.getEndTime();
            if (weeklyGrid.containsKey(t.getDay())) {
                weeklyGrid.get(t.getDay()).put(slot, t);
            }
        }

        // ✅ Pass weeklyGrid to JSP instead of raw list
        request.setAttribute("facultyName", faculty.getFacultyName());
        request.setAttribute("deptName", FacultyDAO.getDeptNameById(faculty.getDeptId()));
        request.setAttribute("todayTimetable", todayTimetable);
        request.setAttribute("weeklyGrid", weeklyGrid); // ✅ Use in JSP

        request.getRequestDispatcher("facultyDashboard.jsp").forward(request, response);
    }
}
