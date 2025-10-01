package controller;

import dao.FacultyDAO;
import dao.StudentDAO;
import dao.DepartmentDAO;
import model.Faculty;
import model.Student;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * Handles login operations for all users: Admin, HOD, Faculty, and Student.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Show login page on GET
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("login.jsp");
        dispatcher.forward(request, response);
    }

    // Handle login on POST
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
        String password = request.getParameter("password") != null ? request.getParameter("password").trim() : "";

        if (email.isEmpty() || password.isEmpty()) {
            response.sendRedirect("login.jsp?error=empty");
            return;
        }

        // ✅ Try faculty first (Admin, HOD, Faculty)
        Faculty user = FacultyDAO.authenticateFaculty(email, password);

        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);

            // Redirect based on role
            switch (user.getRole()) {
                case "Admin":
                    response.sendRedirect("admin.jsp");
                    break;
                case "HOD":
                    response.sendRedirect("hodDashboard");
                    break;
                case "Faculty":
                    response.sendRedirect("facultyDashboard");
                    break;
                default:
                    session.invalidate();
                    response.sendRedirect("login.jsp?error=role");
            }
            return;
        }

        // ✅ Try student next (roll number in password field)
        Student student = StudentDAO.authenticateStudent(email, password);
        if (student != null) {
            student.setRole("Student");

            // ✅ Fetch deptName from deptId
            String deptName = StudentDAO.getDeptNameById(student.getDeptId());
            student.setDeptName(deptName);

            // ✅ Store in session
            HttpSession session = request.getSession();
            session.setAttribute("student", student);
            response.sendRedirect("studentDashboard");
        } else {
            response.sendRedirect("login.jsp?error=invalid");
        }
    }
}
