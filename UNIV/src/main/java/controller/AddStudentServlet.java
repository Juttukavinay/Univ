package controller;

import model.Student;
import model.Faculty;
import dao.StudentDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/AddStudentServlet")
public class AddStudentServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            HttpSession session = request.getSession(false);
            Faculty user = (session != null) ? (Faculty) session.getAttribute("user") : null;

            if (user == null) {
                response.sendRedirect("login.jsp?error=unauthorized");
                return;
            }

            // ✅ Get deptId based on role
            int deptId;
            if ("HOD".equals(user.getRole())) {
                deptId = user.getDeptId(); // HOD's department
            } else if ("Admin".equals(user.getRole())) {
                deptId = Integer.parseInt(request.getParameter("deptId"));
            } else {
                response.sendRedirect("error.jsp?msg=Invalid role");
                return;
            }

            // ✅ Retrieve other form data
            String rollNo = request.getParameter("rollNo");
            String studentName = request.getParameter("studentName");
            String email = request.getParameter("email");
            String batch = request.getParameter("batch");
            int year = Integer.parseInt(request.getParameter("year"));
            int semester = Integer.parseInt(request.getParameter("semester"));

            // ✅ Populate Student object
            Student student = new Student();
            student.setRollNo(rollNo);
            student.setStudentName(studentName);
            student.setEmail(email);
            student.setDeptId(deptId);
            student.setBatch(batch);
            student.setYear(year);
            student.setSemester(semester);

            // ✅ Save to database
            boolean success = StudentDAO.saveStudent(student);

            if (success) {
                response.sendRedirect("viewstudents.jsp?status=success");
            } else {
                response.sendRedirect("error.jsp?msg=Failed to add student");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp?msg=Exception: " + e.getMessage());
        }
    }
}
