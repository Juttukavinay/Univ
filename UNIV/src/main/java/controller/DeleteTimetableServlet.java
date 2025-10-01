package controller;

import dao.TimetableDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;

@WebServlet("/DeleteTimetableServlet")
public class DeleteTimetableServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String timetableIdStr = request.getParameter("timetableId");

        if (timetableIdStr == null || timetableIdStr.isEmpty()) {
            response.sendRedirect("ViewTimetableServlet?error=" + URLEncoder.encode("Invalid timetable ID", "UTF-8"));
            return;
        }

        int timetableId;

        try {
            timetableId = Integer.parseInt(timetableIdStr);
        } catch (NumberFormatException e) {
            response.sendRedirect("ViewTimetableServlet?error=" + URLEncoder.encode("Invalid timetable ID format", "UTF-8"));
            return;
        }

        TimetableDAO dao = new TimetableDAO();
        String deleteResult = dao.deleteTimetableWithReason(timetableId);

        if ("success".equals(deleteResult)) {
            response.sendRedirect("ViewTimetableServlet?message=" + URLEncoder.encode("Deleted successfully", "UTF-8"));
        } else {
            response.sendRedirect("ViewTimetableServlet?error=" + URLEncoder.encode(deleteResult, "UTF-8"));
        }
    }
}
