package controller;

import dao.FacultyDAO;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/EditFacultyServlet")
public class EditFacultyServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	// Show edit form with prefilled faculty data
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String facultyId = request.getParameter("fid");

        if (facultyId != null) {
            try {
                Faculty faculty = FacultyDAO.getFacultyById(facultyId);
                if (faculty != null) {
                    request.setAttribute("faculty", faculty);
                    request.getRequestDispatcher("editFaculty.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        response.sendRedirect("viewFaculty.jsp"); // Redirect on error or null input
    }

    // Handle form submission for updating faculty details
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8"); // Handle UTF-8 input

        try {
            int facultyId = Integer.parseInt(request.getParameter("facultyId"));
            String name = request.getParameter("name");
            String email = request.getParameter("email");
            String role = request.getParameter("role");
            String password = request.getParameter("password");
            int deptId = Integer.parseInt(request.getParameter("deptId"));

            Faculty faculty = new Faculty();
            faculty.setFacultyId(facultyId);
            faculty.setFacultyName(name);
            faculty.setEmail(email);
            faculty.setRole(role);
            faculty.setPassword(password);
            faculty.setDeptId(deptId);

            boolean isUpdated = FacultyDAO.updateFaculty(faculty);

            if (isUpdated) {
                response.sendRedirect("viewFaculty.jsp");
            } else {
                request.setAttribute("errorMessage", "Failed to update faculty details.");
                request.setAttribute("faculty", faculty); // Refill the form
                request.getRequestDispatcher("editFaculty.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "An unexpected error occurred.");
            request.getRequestDispatcher("editFaculty.jsp").forward(request, response);
        }
    }
}
