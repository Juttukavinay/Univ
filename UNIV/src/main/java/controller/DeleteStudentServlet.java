package controller; // Or wherever your servlets are located

import dao.StudentDAO;
import model.Faculty; // Assuming you might want to check user role again, though JSP handles redirect

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/DeleteStudentServlet")
public class DeleteStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Faculty user = (Faculty) session.getAttribute("user");

        // Basic authorization check (though already done in JSP, good practice to re-check)
        if (user == null || (!"Admin".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
            response.sendRedirect("login.jsp");
            return;
        }

        int studentId = 0;
        try {
            studentId = Integer.parseInt(request.getParameter("sid"));
        } catch (NumberFormatException e) {
            session.setAttribute("message", "Invalid student ID provided for deletion.");
            session.setAttribute("messageType", "danger");
            response.sendRedirect("AllStudents.jsp"); // Or ViewStudents.jsp
            return;
        }

        StudentDAO studentDAO = new StudentDAO();
        boolean deleted = studentDAO.deleteStudent(studentId); // Call DAO method

        if (deleted) {
            session.setAttribute("message", "Student deleted successfully!");
            session.setAttribute("messageType", "success");
        } else {
            session.setAttribute("message", "Failed to delete student. Please try again.");
            session.setAttribute("messageType", "danger");
        }

        response.sendRedirect("viewstudents.jsp"); // Redirect back to the student list page
    }
}