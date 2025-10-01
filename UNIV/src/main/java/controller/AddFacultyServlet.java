package controller;

import model.Faculty;
import dao.FacultyDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/AddFacultyServlet")
public class AddFacultyServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Read form inputs
        String name = request.getParameter("facultyName");
        String email = request.getParameter("facultyEmail");
        String password = request.getParameter("facultyPassword");
        String role = request.getParameter("facultyRole");
        int deptId = Integer.parseInt(request.getParameter("deptId"));

        // 2. Create Faculty object
        Faculty newFaculty = new Faculty();
        newFaculty.setFacultyName(name);
        newFaculty.setEmail(email);
        newFaculty.setPassword(password);
        newFaculty.setRole(role);
        newFaculty.setDeptId(deptId);

        // 3. Save to database using DAO
        boolean success = FacultyDAO.insertFaculty(newFaculty);

        // 4. Redirect based on result
        if (success) {
            response.sendRedirect("viewFaculty.jsp");
        } else {
            response.sendRedirect("error.jsp"); // Optional error page
        }
    }
}
