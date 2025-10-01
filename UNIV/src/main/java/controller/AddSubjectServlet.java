package controller;

import dao.SubjectDAO;
import model.Subject;
import java.io.IOException;
import java.math.BigDecimal; // Important: Make sure this is imported
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/addSubject") // This is the correct URL pattern for this servlet
public class AddSubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // This servlet handles only POST requests from the add subject form
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(); // Get the current session to set messages

        try {
            // Extract all form parameters.
            // Using request.getParameter() for string values.
            String courseCode = request.getParameter("courseCode");
            String courseTitle = request.getParameter("courseTitle");
            String batch = request.getParameter("batch");
            String category = request.getParameter("category");

            // Parse numeric parameters. Enclose in try-catch for NumberFormatException
            // if input isn't a valid number.
            int deptId = Integer.parseInt(request.getParameter("deptId"));
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));
            int lectureHours = Integer.parseInt(request.getParameter("lectureHours"));
            int tutorialHours = Integer.parseInt(request.getParameter("tutorialHours"));
            int practicalHours = Integer.parseInt(request.getParameter("practicalHours"));
            BigDecimal credits = new BigDecimal(request.getParameter("credits")); // Use BigDecimal for accuracy

            // Create a new Subject object and populate it with the extracted data
            Subject subject = new Subject();
            subject.setCourseCode(courseCode);
            subject.setCourseTitle(courseTitle);
            subject.setDeptId(deptId);
            subject.setBatch(batch);
            subject.setYear(year);
            subject.setSemester(semester);
            subject.setLectureHours(lectureHours);
            subject.setTutorialHours(tutorialHours);
            subject.setPracticalHours(practicalHours);
            subject.setCredits(credits);
            subject.setCategory(category);

            // Use the SubjectDAO to add the subject to the database
            SubjectDAO dao = new SubjectDAO();
            if (dao.addSubject(subject)) {
                // If adding the subject is successful, set a success message in the session
                session.setAttribute("message", "✅ Subject added successfully!");
                session.setAttribute("messageType", "success"); // Bootstrap class for success alert
            } else {
                // If adding the subject fails (e.g., DB error, duplicate key), set an error message
                session.setAttribute("message", "❌ Failed to add subject. Please check inputs or try again.");
                session.setAttribute("messageType", "danger"); // Bootstrap class for error alert
            }

            // Redirect the user back to the ViewSubjects page.
            // This is crucial because the JSP is responsible for rendering the updated list
            // and displaying the flash message.
            response.sendRedirect("ViewSubjects"); // Ensure this matches your ViewSubjects servlet's mapping

        } catch (NumberFormatException e) {
            // Handle cases where a number input (like deptId, year, credits) is not a valid number
            e.printStackTrace(); // Print stack trace for debugging purposes
            session.setAttribute("message", "⚠️ Invalid input format for numeric fields. Please enter valid numbers.");
            session.setAttribute("messageType", "warning"); // Bootstrap class for warning alert
            response.sendRedirect("ViewSubjects"); // Redirect back to show the error
        } catch (Exception e) {
            // Catch any other unexpected exceptions (e.g., issues with database connection, DAO methods)
            e.printStackTrace(); // Print stack trace for debugging purposes
            session.setAttribute("message", "❌ An unexpected error occurred while adding the subject: " + e.getMessage());
            session.setAttribute("messageType", "danger"); // Bootstrap class for danger alert
            response.sendRedirect("ViewSubjects"); // Redirect back to show the error
        }
    }
}