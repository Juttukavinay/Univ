package controller;

import dao.DynamicDataDAO;
import util.DBUtil;

import java.io.*;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/DynamicDataServlet")
public class DynamicDataServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        String action = request.getParameter("action");

        DynamicDataDAO dao = new DynamicDataDAO();

        try (Connection conn = DBUtil.getConnection()) {
            switch (action) {
                case "getDepartments":
                    dao.getDepartments(conn, out);
                    break;
                case "getBatches":
                    dao.getBatches(conn, out, Integer.parseInt(request.getParameter("deptId")));
                    break;
                case "getYears":
                    dao.getYears(conn, out,
                            Integer.parseInt(request.getParameter("deptId")),
                            request.getParameter("batch"));
                    break;
                case "getSemesters":
                    dao.getSemesters(conn, out,
                            Integer.parseInt(request.getParameter("deptId")),
                            request.getParameter("batch"),
                            Integer.parseInt(request.getParameter("year")));
                    break;
                case "getSubjects":
                    dao.getSubjects(conn, out,
                            Integer.parseInt(request.getParameter("deptId")),
                            request.getParameter("batch"),
                            Integer.parseInt(request.getParameter("year")),
                            Integer.parseInt(request.getParameter("semester")));
                    break;
                case "getFaculty":
                    dao.getFaculty(conn, out,
                            Integer.parseInt(request.getParameter("deptId")));
                    break;
                default:
                    out.println("<option value=''>Invalid Action</option>");
            }
        } catch (SQLException e) {
            out.println("<option value=''>DB Error: " + e.getMessage() + "</option>");
            e.printStackTrace();
        }
    }
}
