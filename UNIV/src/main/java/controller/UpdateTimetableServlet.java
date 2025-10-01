package controller;

import dao.TimetableDAO;
import model.Timetable;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Time;

@WebServlet("/UpdateTimetableServlet")
public class UpdateTimetableServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int timetableId = Integer.parseInt(request.getParameter("timetableId"));
        String day = request.getParameter("day");
        Time startTime = Time.valueOf(request.getParameter("startTime") + ":00");
        Time endTime = Time.valueOf(request.getParameter("endTime") + ":00");
        String roomNo = request.getParameter("roomNo");
        int subjectId = Integer.parseInt(request.getParameter("subjectId"));
        int facultyId = Integer.parseInt(request.getParameter("facultyId"));

        TimetableDAO dao = new TimetableDAO();
        boolean success = dao.updateTimetable(new Timetable(timetableId, day, startTime, endTime, roomNo, subjectId, facultyId));

        if (success) {
            response.sendRedirect("ViewTimetableServlet");
        } else {
            request.setAttribute("error", "Update failed.");
            request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
        }
    }
}
