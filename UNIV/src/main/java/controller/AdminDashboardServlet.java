package controller;

import dao.DepartmentDAO;
import model.Department;
import model.Faculty;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * AdminDashboardServlet is responsible for handling admin access to the dashboard,
 * including fetching department data to display dynamic cards per department.
 */
@WebServlet("/adminDashboard")
public class AdminDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private DepartmentDAO departmentDAO;

    @Override
    public void init() throws ServletException {
        departmentDAO = new DepartmentDAO();  // Ensure DAO is properly initialized
    }

    /**
     * Handles GET requests: Checks admin session and loads department data.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if session exists
        HttpSession session = request.getSession(false);
        Faculty user = (session != null) ? (Faculty) session.getAttribute("user") : null;

        // Redirect to login if user is not admin
        if (user == null || !"Admin".equals(user.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Fetch department list
        List<Department> departments = departmentDAO.getAllDepartments();

        // Set data to request scope
        request.setAttribute("departments", departments);

        // Forward to JSP page
        RequestDispatcher dispatcher = request.getRequestDispatcher("admin.jsp");
        dispatcher.forward(request, response);
    }

    /**
     * Optional: Redirect POST to GET for safety.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}  // <-- Make sure this closing brace is here for the class.
