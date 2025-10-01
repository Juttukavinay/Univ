package controller;

import dao.SubjectDAO;
import model.Faculty;
import model.Subject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/ViewSubjects")
public class ViewSubjectsServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get the current user (Faculty) from session
        Faculty user = (Faculty) request.getSession().getAttribute("user");

        if (user == null) {
            // If no user is logged in, redirect to login page
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        // Get the user's role and department ID
        String role = user.getRole();
        int deptId = user.getDeptId();

        // List to hold the subjects
        List<Subject> subjects = null;

        try {
            SubjectDAO subjectDAO = new SubjectDAO();

            // Admin can see all subjects
            if ("Admin".equals(role)) {
                subjects = subjectDAO.getAllSubjects();
            } else if ("HOD".equals(role)) {
                // HOD can see subjects related to their department
                subjects = subjectDAO.getSubjectsByDeptId(deptId);
            }

            // Set the subjects attribute to be used in the JSP
            request.setAttribute("subjects", subjects);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error fetching subjects: " + e.getMessage());
        }

        // Forward the request to the JSP page to display the subjects
        request.getRequestDispatcher("/ViewSubjects.jsp").forward(request, response);
    }
}
