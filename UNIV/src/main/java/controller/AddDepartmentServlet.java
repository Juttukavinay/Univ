package controller;

import dao.DepartmentDAO;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/addDepartment")  // This annotation maps the servlet to the /addDepartment URL
public class AddDepartmentServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	// Handles POST requests to add a new department
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String deptName = request.getParameter("deptName");

        // Call the DAO to add the department
        boolean success = DepartmentDAO.addDepartment(deptName);

        // Redirect based on success or failure
        if (success) {
            response.sendRedirect("admin.jsp?success=true");
        } else {
            response.sendRedirect("admin.jsp?error=true");
        }
    }
}
