package controller;

import dao.DepartmentDAO;
import model.Department;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import javax.servlet.RequestDispatcher;
import java.io.IOException;
import java.util.List;

/**
 * Servlet to handle viewing all departments
 */
@WebServlet("/viewDepartments")
public class ViewDepartmentsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /**
     * Handles GET requests to fetch and display all departments.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        DepartmentDAO dao = new DepartmentDAO();
        List<Department> deptList = dao.getAllDepartments();

        request.setAttribute("departments", deptList);
        RequestDispatcher rd = request.getRequestDispatcher("viewDepartment.jsp");
        rd.forward(request, response);
    }
}
