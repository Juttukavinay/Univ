package controller;

import model.Department;
import model.Faculty;
import dao.DepartmentDAO;
import dao.FacultyDAO;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/viewDepartmentDetails")
public class ViewDepartmentDetailsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            int deptId = Integer.parseInt(request.getParameter("deptId"));

            DepartmentDAO departmentDAO = new DepartmentDAO();
            FacultyDAO facultyDAO = new FacultyDAO();

            Department department = departmentDAO.getDepartmentById(deptId);
            List<Faculty> facultyList = facultyDAO.getFacultyByDeptWithDeptName(deptId);

            // Fetch the HOD faculty object by deptId
            Faculty hod = facultyDAO.getHodByDeptId(deptId);

            request.setAttribute("department", department);
            request.setAttribute("facultyList", facultyList);
            request.setAttribute("hod", hod);

            RequestDispatcher rd = request.getRequestDispatcher("viewDepartmentDetails.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid department ID.");
        }
    }
}
