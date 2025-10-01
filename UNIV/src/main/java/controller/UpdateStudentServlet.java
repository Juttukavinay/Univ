package controller;

import dao.StudentDAO;
import model.Student;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/UpdateStudentServlet")
public class UpdateStudentServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            int studentId = Integer.parseInt(request.getParameter("studentId"));
            String rollNo = request.getParameter("rollNo");
            String studentName = request.getParameter("studentName");
            String email = request.getParameter("email");
            int deptId = Integer.parseInt(request.getParameter("deptId"));
            String batch = request.getParameter("batch");
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));

            Student student = new Student(studentId, rollNo, studentName, email, deptId, batch, year, semester);
            boolean updated = StudentDAO.updateStudent(student);

            if (updated) {
                response.sendRedirect("viewstudents.jsp");
            } else {
                response.sendRedirect("editstudent.jsp?sid=" + studentId);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("students.jsp");
        }
    }
}
