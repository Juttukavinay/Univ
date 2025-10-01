package controller;

import dao.StudentDAO;
import model.Student;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/updateStudentProfile")
public class UpdateStudentProfileServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("student") == null) {
            response.sendRedirect("login.jsp?error=session");
            return;
        }

        Student student = (Student) session.getAttribute("student");

        // Get updated form values
        String studentName = request.getParameter("studentName");
        String email = request.getParameter("email");
        int year = Integer.parseInt(request.getParameter("year"));
        int semester = Integer.parseInt(request.getParameter("semester"));

        // Update the student object
        student.setStudentName(studentName);
        student.setEmail(email);
        student.setYear(year);
        student.setSemester(semester);

        boolean updated = StudentDAO.updateStudentProfile(student);
        if (updated) {
            session.setAttribute("student", student); // update session
            response.sendRedirect("studentDashboard");
        } else {
            response.sendRedirect("studentDashboard");
        }
    }
}
