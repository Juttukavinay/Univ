package controller;

import dao.AttendanceDAO;
import dao.TimetableDAO;
import model.Attendance;
import model.Student;
import model.Timetable;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/studentDashboard")
public class StudentDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("student") == null) {
            response.sendRedirect("login.jsp?error=session");
            return;
        }

        Student student = (Student) session.getAttribute("student");

        // ✅ Load timetable based on deptId, batch, year, semester
        TimetableDAO timetableDAO = new TimetableDAO();
        List<Timetable> timetableList = timetableDAO.getTimetableForStudent(
            student.getDeptId(),
            student.getBatch(),
            student.getYear(),
            student.getSemester()
        );

        // ✅ Load attendance
        AttendanceDAO attendanceDAO = new AttendanceDAO();
        List<Attendance> attendanceList = attendanceDAO.getAttendanceByStudentId(student.getStudentId());

        // ✅ Set attributes for JSP
        request.setAttribute("student", student);
        request.setAttribute("studentName", student.getStudentName());
        request.setAttribute("rollNo", student.getRollNo());
        request.setAttribute("deptName", student.getDeptName());
        request.setAttribute("deptId", student.getDeptId());
        request.setAttribute("batch", student.getBatch());
        request.setAttribute("year", student.getYear());
        request.setAttribute("semester", student.getSemester());
        request.setAttribute("timetable", timetableList);
        request.setAttribute("attendanceList", attendanceList);

        // ✅ Forward to dashboard view
        request.getRequestDispatcher("studentDashboard.jsp").forward(request, response);
    }
}
