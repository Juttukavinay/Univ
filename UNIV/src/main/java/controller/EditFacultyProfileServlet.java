package controller;

import dao.FacultyDAO;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/EditFacultyProfileServlet")
public class EditFacultyProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp?error=session");
            return;
        }

        Faculty sessionUser = (Faculty) session.getAttribute("user");

        // Only Faculty can update their profile
        if (!"Faculty".equals(sessionUser.getRole())) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        try {
            // Retrieve form data
            int facultyId = Integer.parseInt(request.getParameter("facultyId"));
            String name = request.getParameter("facultyName").trim();
            String email = request.getParameter("email").trim();
            String password = request.getParameter("password");

            // If password field is empty, retain old password
            if (password == null || password.trim().isEmpty()) {
                password = sessionUser.getPassword();
            }

            // Create updated faculty object
            Faculty updatedFaculty = new Faculty();
            updatedFaculty.setFacultyId(facultyId);
            updatedFaculty.setFacultyName(name);
            updatedFaculty.setEmail(email);
            updatedFaculty.setPassword(password);
            updatedFaculty.setRole(sessionUser.getRole());
            updatedFaculty.setDeptId(sessionUser.getDeptId());

            boolean success = FacultyDAO.updateFacultyProfile(updatedFaculty);

            if (success) {
                // Update session user with new values
                sessionUser.setFacultyName(name);
                sessionUser.setEmail(email);
                sessionUser.setPassword(password);
                session.setAttribute("user", sessionUser);

                // Redirect to dashboard with success message
                response.sendRedirect("facultyDashboard?msg=Profile updated successfully");

            } else {
                response.sendRedirect("editFacultyProfile.jsp?msg=Update failed.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("editFacultyProfile.jsp?msg=An error occurred. Please try again.");
        }
    }
}
