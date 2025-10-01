package controller;

import dao.TimetableDAO;
import dao.FacultyDAO;
import dao.SubjectDAO;
import dao.DepartmentDAO;
import model.Timetable;
import model.Faculty;
import model.Subject;
import model.Department;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Time;
import java.util.List;

@WebServlet("/TimetableUpdateServlet")
public class TimetableUpdateServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int timetableId = Integer.parseInt(request.getParameter("timetableId"));
            int deptId = Integer.parseInt(request.getParameter("deptId"));
            String batch = request.getParameter("batch");
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));
            String day = request.getParameter("day");
            Time startTime = Time.valueOf(request.getParameter("startTime"));
            Time endTime = Time.valueOf(request.getParameter("endTime"));
            int subjectId = Integer.parseInt(request.getParameter("subjectId"));
            int facultyId = Integer.parseInt(request.getParameter("facultyId"));
            String roomNo = request.getParameter("roomNo");

            // Create updated Timetable object
            Timetable timetable = new Timetable();
            timetable.setTimetableId(timetableId);
            timetable.setDeptId(deptId);
            timetable.setBatch(batch);
            timetable.setYear(year);
            timetable.setSemester(semester);
            timetable.setDay(day);
            timetable.setStartTime(startTime);
            timetable.setEndTime(endTime);
            timetable.setSubjectId(subjectId);
            timetable.setFacultyId(facultyId);
            timetable.setRoomNo(roomNo);

            // Update the record in DB
            TimetableDAO dao = new TimetableDAO();
            boolean success = dao.updateTimetable(timetable);

            if (success) {
                response.sendRedirect("ViewTimetableServlet");
            } else {
                // Load faculties, subjects, and departments when update fails
                FacultyDAO facultyDAO = new FacultyDAO();
                SubjectDAO subjectDAO = new SubjectDAO();
                DepartmentDAO departmentDAO = new DepartmentDAO();

                List<Faculty> faculties = facultyDAO.getAllFaculty();
                List<Subject> subjects = subjectDAO.getAllSubjects();
                List<Department> departments = departmentDAO.getAllDepartments();

                // Convert facultyId to String (if needed)
                Faculty faculty = facultyDAO.getFacultyById(String.valueOf(facultyId));

                // Pass the data back to the JSP
                request.setAttribute("error", "UpdateFailed");
                request.setAttribute("timetable", timetable);
                request.setAttribute("faculties", faculties);
                request.setAttribute("subjects", subjects);
                request.setAttribute("departments", departments);
                request.setAttribute("faculty", faculty);  // Passing the faculty to the JSP

                request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();

            // Handle exception and forward with error message
            FacultyDAO facultyDAO = new FacultyDAO();
            SubjectDAO subjectDAO = new SubjectDAO();
            DepartmentDAO departmentDAO = new DepartmentDAO();

            List<Faculty> faculties = facultyDAO.getAllFaculty();
            List<Subject> subjects = subjectDAO.getAllSubjects();
            List<Department> departments = departmentDAO.getAllDepartments();

            // Set attributes to be used in the JSP on error
            request.setAttribute("error", "ExceptionOccurred");
            request.setAttribute("faculties", faculties);
            request.setAttribute("subjects", subjects);
            request.setAttribute("departments", departments);

            // Forward to the edit page with the error message and existing timetable data
            request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
        }
    }
}
