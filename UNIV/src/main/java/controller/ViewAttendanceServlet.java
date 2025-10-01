package controller;

import dao.AttendanceDAO;
import model.Attendance;
import model.Faculty; // Make sure you have your Faculty model imported

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/ViewAttendanceServlet")
public class ViewAttendanceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // No need for an instance of AttendanceDAO if all methods used are static.
    // If you prefer instance methods, you would keep:
    // private AttendanceDAO attendanceDAO;

    @Override
    public void init() throws ServletException {
        // If AttendanceDAO methods are static, init() is not strictly needed for DAO instantiation.
        // If they are instance methods, uncomment the line below:
        // attendanceDAO = new AttendanceDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false); // Do not create a new session if one doesn't exist

        // 1. Authentication and Authorization Check
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        Faculty user = (Faculty) session.getAttribute("user");
        String role = user.getRole();
        int deptId = user.getDeptId(); // Assuming Faculty model has getDeptId()

        try {
            List<Attendance> batchSummary = null;
            List<Attendance> subjectSummary = null;
            List<Attendance> facultySummary = null;
            List<Attendance> detailedAttendanceRecords = null; // To hold the more granular list

            // 2. Role-Based Data Retrieval
            if ("Admin".equalsIgnoreCase(role)) {
                // Admin sees overall summaries for the entire institution
                System.out.println("Admin user (" + user.getFacultyName() + ") accessing overall attendance data.");
                batchSummary = AttendanceDAO.getBatchWiseSummaryAll();
                subjectSummary = AttendanceDAO.getSubjectWiseSummaryAll();
                facultySummary = AttendanceDAO.getFacultyWiseSummaryAll();
                detailedAttendanceRecords = AttendanceDAO.getAllDetailedAttendances(); // Get all detailed records for Admin

                // Set a flag for JSP to conditionally display content
                request.setAttribute("isAdmin", true);
            } else if ("HOD".equalsIgnoreCase(role)) {
                // HOD sees summaries specifically for their department
                System.out.println("HOD user (" + user.getFacultyName() + ", Dept ID: " + deptId + ") accessing department-specific attendance data.");
                batchSummary = AttendanceDAO.getBatchWiseSummaryByDept(deptId);
                subjectSummary = AttendanceDAO.getSubjectWiseSummaryByDept(deptId);
                facultySummary = AttendanceDAO.getFacultyWiseSummaryByDept(deptId);
                detailedAttendanceRecords = AttendanceDAO.getDetailedAttendancesByDept(deptId); // Get detailed records for their department

                // Set a flag for JSP to conditionally display content
                request.setAttribute("isHOD", true);
            } else {
                // Any other role (e.g., general Faculty, Student) is not authorized for this view
                System.out.println("Unauthorized role (" + role + ") attempted to access attendance summary.");
                response.sendRedirect("login.jsp?error=unauthorizedRole");
                return;
            }

            // 3. Set Data as Request Attributes
            request.setAttribute("batchSummary", batchSummary);
            request.setAttribute("subjectSummary", subjectSummary);
            request.setAttribute("facultySummary", facultySummary);
            request.setAttribute("detailedAttendanceRecords", detailedAttendanceRecords); // Pass detailed records to JSP

            // 4. Forward to JSP for Display
            request.getRequestDispatcher("viewAllAttendance.jsp").forward(request, response);

        } catch (SQLException e) {
            // Handle database errors
            System.err.println("Database error in ViewAttendanceServlet: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "A database error occurred while retrieving attendance data. Please try again later.");
            request.getRequestDispatcher("errorPage.jsp").forward(request, response);
        } catch (Exception e) {
            // Catch any other unexpected errors
            System.err.println("Unexpected error in ViewAttendanceServlet: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An unexpected error occurred. Please contact system support.");
            request.getRequestDispatcher("errorPage.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // For a view servlet, GET is usually sufficient. Direct POST requests to doGet.
        doGet(req, resp);
    }
}