package controller;

import dao.SubjectDAO;
import model.Subject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/EditSubjectServlet")
public class EditSubjectServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int subjectId = Integer.parseInt(request.getParameter("subjectId"));

        SubjectDAO subjectDAO = new SubjectDAO();
        Subject subject = subjectDAO.getSubjectById(subjectId);

        if (subject != null) {
            request.setAttribute("subject", subject);
            request.getRequestDispatcher("editSubject.jsp").forward(request, response);
        } else {
            response.sendRedirect("ViewSubjects?error=SubjectNotFound");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            int subjectId = Integer.parseInt(request.getParameter("subjectId"));
            String courseCode = request.getParameter("courseCode");
            String courseTitle = request.getParameter("courseTitle");
            int deptId = Integer.parseInt(request.getParameter("deptId"));
            String batch = request.getParameter("batch");
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));
            int lectureHours = Integer.parseInt(request.getParameter("lectureHours"));
            int tutorialHours = Integer.parseInt(request.getParameter("tutorialHours"));
            int practicalHours = Integer.parseInt(request.getParameter("practicalHours"));
            BigDecimal credits = new BigDecimal(request.getParameter("credits"));
            String category = request.getParameter("category");
            
            Subject updatedSubject = new Subject(
                subjectId, courseCode, courseTitle, deptId, batch,
                year, semester, lectureHours, tutorialHours, practicalHours, credits, category
            );

            SubjectDAO subjectDAO = new SubjectDAO();
            boolean isUpdated = subjectDAO.updateSubject(updatedSubject);

            if (isUpdated) {
                // ✅ Redirect to the servlet, not JSP, to refresh subject list
                response.sendRedirect("ViewSubjects");
            } else {
                response.sendRedirect("ViewSubjects?error=UpdateFailed");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("ViewSubjects?error=Exception");
        }
    }
}
