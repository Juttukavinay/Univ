package controller;

import dao.FacultyDAO;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/DeleteFacultyServlet")
public class DeleteFacultyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Faculty user = (Faculty) session.getAttribute("user");

        // Basic authorization check: Only Admin can delete faculty
        // If HOD is also allowed, adjust this condition
        if (user == null || !"Admin".equals(user.getRole())) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String facultyIdParam = request.getParameter("fid"); // Get faculty ID from URL parameter

        if (facultyIdParam != null && !facultyIdParam.isEmpty()) {
            try {
                int facultyId = Integer.parseInt(facultyIdParam);

                boolean deleted = FacultyDAO.deleteFaculty(facultyId); // Call DAO method to delete

                if (deleted) {
                    session.setAttribute("message", "Faculty member deleted successfully!");
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Failed to delete faculty member. They might be linked to other records (e.g., subjects, timetables).");
                    session.setAttribute("messageType", "danger");
                }

            } catch (NumberFormatException e) {
                session.setAttribute("message", "Invalid Faculty ID format.");
                session.setAttribute("messageType", "danger");
                System.err.println("Error: Invalid faculty ID format for deletion: " + facultyIdParam);
                e.printStackTrace();
            } catch (Exception e) { // Catching general Exception for simplicity, can be more specific
                session.setAttribute("message", "An error occurred during faculty deletion: " + e.getMessage());
                session.setAttribute("messageType", "danger");
                System.err.println("Error deleting faculty: " + e.getMessage());
                e.printStackTrace();
            }
        } else {
            session.setAttribute("message", "Faculty ID not provided for deletion.");
            session.setAttribute("messageType", "warning");
        }

        response.sendRedirect("viewFaculty.jsp"); // Redirect back to the faculty list page
    }
}