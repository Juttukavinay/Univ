package controller;

import dao.SubjectDAO;
import model.Faculty; // Assuming Faculty model contains role for authorization

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/DeleteSubjectServlet")
public class DeleteSubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Faculty user = (Faculty) session.getAttribute("user");

        // Authorization check: Only Admin or HOD can delete subjects
        if (user == null || (!"Admin".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
            session.setAttribute("message", "You are not authorized to delete subjects.");
            session.setAttribute("messageType", "danger");
            response.sendRedirect("ViewSubjects.jsp"); // Redirect back to subjects page
            return;
        }

        String subjectIdParam = request.getParameter("subjectId"); // Get subject ID from URL parameter

        if (subjectIdParam != null && !subjectIdParam.isEmpty()) {
            try {
                int subjectId = Integer.parseInt(subjectIdParam);

                boolean deleted = SubjectDAO.deleteSubject(subjectId); // Call DAO method to delete

                if (deleted) {
                    session.setAttribute("message", "Subject deleted successfully!");
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Failed to delete subject. It might be linked to other records (e.g., faculty assignments, timetable entries, student enrollments).");
                    session.setAttribute("messageType", "danger");
                }

            } catch (NumberFormatException e) {
                session.setAttribute("message", "Invalid Subject ID format.");
                session.setAttribute("messageType", "danger");
                System.err.println("Error: Invalid subject ID format for deletion: " + subjectIdParam);
                e.printStackTrace();
            } catch (SQLException e) { // Catching SQLException specifically for database errors
                String errorMessage = "Database error during subject deletion. " + e.getMessage();
                if (e.getSQLState() != null && e.getSQLState().startsWith("23")) { // SQLState 23xxx is for integrity constraint violation
                    errorMessage = "Cannot delete subject because it is linked to other records (e.g., timetable, faculty, students). Please remove linked data first.";
                }
                session.setAttribute("message", errorMessage);
                session.setAttribute("messageType", "danger");
                System.err.println("SQL Error deleting subject: " + e.getMessage());
                e.printStackTrace();
            } catch (Exception e) { // Catch any other unexpected exceptions
                session.setAttribute("message", "An unexpected error occurred during subject deletion: " + e.getMessage());
                session.setAttribute("messageType", "danger");
                System.err.println("Error deleting subject: " + e.getMessage());
                e.printStackTrace();
            }
        } else {
            session.setAttribute("message", "Subject ID not provided for deletion.");
            session.setAttribute("messageType", "warning");
        }

        response.sendRedirect("ViewSubjects"); // Redirect back to the subjects list page
    }
}