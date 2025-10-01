package controller;

import dao.StudentDAO;
import model.Student;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/EditStudentServlet")
public class EditStudentServlet extends HttpServlet {
    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            int studentId = Integer.parseInt(request.getParameter("sid"));
            Student student = StudentDAO.getStudentById(studentId);

            if (student != null) {
                request.setAttribute("student", student);
                RequestDispatcher rd = request.getRequestDispatcher("editstudent.jsp");
                rd.forward(request, response);
            } else {
                response.sendRedirect("students.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("students.jsp");
        }
    }
}
