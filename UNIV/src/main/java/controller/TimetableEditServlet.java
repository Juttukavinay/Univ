package controller;

import dao.FacultyDAO;
import dao.SubjectDAO;
import dao.TimetableDAO;
import dao.DepartmentDAO;  // Import the DepartmentDAO
import model.Faculty;
import model.Subject;
import model.Timetable;
import model.Department;  // Import the Department model

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/TimetableEditServlet")
public class TimetableEditServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        int timetableId = Integer.parseInt(request.getParameter("id"));

        TimetableDAO timetableDAO = new TimetableDAO();
        FacultyDAO facultyDAO = new FacultyDAO();
        SubjectDAO subjectDAO = new SubjectDAO();
        DepartmentDAO departmentDAO = new DepartmentDAO();

        Timetable timetable = timetableDAO.getTimetableById(timetableId);

        if (timetable != null) {
            // Get all unfiltered lists
            List<Faculty> faculties = facultyDAO.getAllFaculty();
            List<Subject> subjects = subjectDAO.getAllSubjects();
            List<Department> departments = departmentDAO.getAllDepartments();

            // Set all to request
            request.setAttribute("timetable", timetable);
            request.setAttribute("faculties", faculties);
            request.setAttribute("subjects", subjects);
            request.setAttribute("departments", departments);

            request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
        } else {
            response.sendRedirect("ViewTimetableServlet?error=TimetableNotFound");
        }
    }
}
