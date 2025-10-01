package controller;

import dao.TimetableDAO;
import model.Timetable;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.*;

@WebServlet("/ViewTimetableServlet")
public class ViewTimetableServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // Get logged-in user from session
            Faculty user = (Faculty) request.getSession().getAttribute("user");
            if (user == null) {
                response.sendRedirect("login.jsp?error=unauthorized");
                return;
            }

            String role = user.getRole();
            int deptId = user.getDeptId();

            TimetableDAO timetableDAO = new TimetableDAO();

            if ("Admin".equalsIgnoreCase(role)) {
                // Admin: get all timetables grouped by dept and batch
                List<Timetable> allTimetables = timetableDAO.getAllTimetables();
                Map<String, Map<String, List<Timetable>>> timetablesByDeptAndBatch = new LinkedHashMap<>();

                for (Timetable tt : allTimetables) {
                    String deptName = timetableDAO.getDeptNameById(tt.getDeptId());
                    String batch = tt.getBatch();

                    timetablesByDeptAndBatch
                        .computeIfAbsent(deptName, k -> new LinkedHashMap<>())
                        .computeIfAbsent(batch, k -> new ArrayList<>())
                        .add(tt);
                }

                request.setAttribute("timetablesByDeptAndBatch", timetablesByDeptAndBatch);

            } else if ("HOD".equalsIgnoreCase(role)) {
                // HOD: get timetables only for their department grouped by batch
                List<Timetable> deptTimetables = timetableDAO.getTimetablesByDeptId(deptId);
                Map<String, List<Timetable>> timetablesByBatch = new LinkedHashMap<>();

                for (Timetable tt : deptTimetables) {
                    String batch = tt.getBatch();
                    timetablesByBatch.computeIfAbsent(batch, k -> new ArrayList<>()).add(tt);
                }

                request.setAttribute("timetablesByBatch", timetablesByBatch);
                request.setAttribute("deptName", timetableDAO.getDeptNameById(deptId));
            } else {
                // For other roles, show unauthorized or empty
                request.setAttribute("error", "You are not authorized to view the timetable.");
            }

            // Forward to JSP
            request.getRequestDispatcher("viewTimetable.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("text/plain");
            response.getWriter().println("Error fetching timetables:");
            response.getWriter().println(e.toString());
        }
    }
}
