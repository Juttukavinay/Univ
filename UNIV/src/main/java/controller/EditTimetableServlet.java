package controller;

import dao.FacultyDAO;
import dao.SubjectDAO;
import dao.TimetableDAO;
import model.Faculty;
import model.Subject;
import model.Timetable;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/EditTimetableServlet")
public class EditTimetableServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int timetableId = Integer.parseInt(request.getParameter("timetableId"));
        TimetableDAO timetableDAO = new TimetableDAO();
        SubjectDAO subjectDAO = new SubjectDAO();
        FacultyDAO facultyDAO = new FacultyDAO();

        Timetable timetable = timetableDAO.getTimetableById(timetableId);
        List<Subject> subjectList = subjectDAO.getSubjectsByDeptAndSem(timetable.getDeptId(), timetable.getSemester());
        List<Faculty> facultyList = facultyDAO.getFacultyByDept(timetable.getDeptId());

        request.setAttribute("timetable", timetable);
        request.setAttribute("subjectList", subjectList);
        request.setAttribute("facultyList", facultyList);

        request.getRequestDispatcher("editTimetable.jsp").forward(request, response);
    }
}
