package controller;

import dao.TimetableDAO;
import model.Timetable;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Time;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/AddTimetableServlet")
public class AddTimetableServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String deptId = request.getParameter("deptId");
            String batch = request.getParameter("batch");
            String yearStr = request.getParameter("year");
            String semesterStr = request.getParameter("semester");
            String day = request.getParameter("day");
            String startTime = request.getParameter("startTime");
            String endTime = request.getParameter("endTime");
            String subjectId = request.getParameter("subjectId");
            String facultyId = request.getParameter("facultyId");
            String roomNo = request.getParameter("roomNo");

            if (deptId == null || batch == null || yearStr == null || semesterStr == null ||
                day == null || startTime == null || endTime == null ||
                subjectId == null || facultyId == null || roomNo == null ||
                deptId.isEmpty() || batch.isEmpty() || yearStr.isEmpty() || semesterStr.isEmpty() ||
                day.isEmpty() || startTime.isEmpty() || endTime.isEmpty() ||
                subjectId.isEmpty() || facultyId.isEmpty() || roomNo.isEmpty()) {
                response.sendRedirect("addTimetable.jsp?status=error&msg=Missing+fields");
                return;
            }

            int year = Integer.parseInt(yearStr);
            int semester = Integer.parseInt(semesterStr);

            SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
            Date startDate = sdf.parse(startTime);
            Time sqlStartTime = new Time(startDate.getTime());

            Date endDate = sdf.parse(endTime);
            Time sqlEndTime = new Time(endDate.getTime());

            Timetable t = new Timetable();
            t.setDeptId(Integer.parseInt(deptId));
            t.setBatch(batch);
            t.setYear(year);
            t.setSemester(semester);
            t.setDay(day);
            t.setStartTime(sqlStartTime);
            t.setEndTime(sqlEndTime);
            t.setSubjectId(Integer.parseInt(subjectId));
            t.setFacultyId(Integer.parseInt(facultyId));
            t.setRoomNo(roomNo);

            TimetableDAO dao = new TimetableDAO();
            boolean hasConflict = dao.isSlotConflict(t);

            if (hasConflict) {
                // Slot already used
                request.setAttribute("errorMessage", "Slot already occupied by another class, faculty, or room. Please choose another time.");
                request.getRequestDispatcher("addTimetable.jsp").forward(request, response);
            } else {
                boolean inserted = dao.addTimetable(t);
                if (inserted) {
                    response.sendRedirect("ViewTimetableServlet?status=success");
                } else {
                    request.setAttribute("errorMessage", "Insertion failed. Try again.");
                    request.getRequestDispatcher("addTimetable.jsp").forward(request, response);
                }
            }

        } catch (NumberFormatException e) {
            response.sendRedirect("addTimetable.jsp?status=error&msg=Invalid+Year+or+Semester");
        } catch (Exception e) {
            response.sendRedirect("addTimetable.jsp?status=error&msg=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("addTimetable.jsp").forward(request, response);
    }
}
