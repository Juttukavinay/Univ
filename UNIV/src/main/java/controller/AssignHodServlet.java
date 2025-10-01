package controller;

import dao.FacultyDAO;
import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/AssignHodServlet")
public class AssignHodServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            int deptId = Integer.parseInt(request.getParameter("deptId"));
            int newHodId = Integer.parseInt(request.getParameter("facultyId"));

            FacultyDAO facultyDAO = new FacultyDAO();

            // Step 1: Remove existing HOD role if exists
            Faculty existingHod = facultyDAO.getHodByDeptId(deptId);
            if (existingHod != null) {
                facultyDAO.updateFacultyRole(existingHod.getFacultyId(), "Faculty");
            }

            // Step 2: Assign new HOD
            boolean updated = facultyDAO.updateFacultyRole(newHodId, "HOD");

            if (updated) {
                response.sendRedirect("viewDepartmentDetails?deptId=" + deptId + "&msg=hod_updated");
            } else {
                response.sendRedirect("viewDepartmentDetails?deptId=" + deptId + "&error=hod_update_failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewDepartmentDetails?error=invalid_data");
        }
    }
}
