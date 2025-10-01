package controller;

import dao.FacultyDAO;

import model.Faculty;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.util.*;

@WebServlet("/uploadFacultyServlet")
@MultipartConfig
public class UploadFacultyServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Part filePart = request.getPart("csvFile");

        if (filePart != null) {
            InputStream fileContent = filePart.getInputStream();
            BufferedReader reader = new BufferedReader(new InputStreamReader(fileContent));
            String line;

            List<Faculty> uploadedFaculty = new ArrayList<>();

            while ((line = reader.readLine()) != null) {
                String[] data = line.split(",");

                if (data.length == 5) {
                    String name = data[0].trim();
                    String email = data[1].trim();
                    String password = data[2].trim();
                    String role = data[3].trim();
                    int deptId;

                    try {
                        deptId = Integer.parseInt(data[4].trim());
                    } catch (NumberFormatException e) {
                        System.out.println("Invalid deptId: " + data[4]);
                        continue;
                    }

                    Faculty faculty = new Faculty();
                    faculty.setFacultyName(name);
                    faculty.setEmail(email);
                    faculty.setPassword(password);
                    faculty.setRole(role);
                    faculty.setDeptId(deptId);

                    boolean success = FacultyDAO.addFaculty(faculty);
                    if (success) {
                        faculty.setDeptName(FacultyDAO.getDeptNameById(deptId));
                        uploadedFaculty.add(faculty);
                    } else {
                        System.out.println("Insertion failed for: " + name);
                    }
                } else {
                    System.out.println("Skipping malformed line: " + line);
                }
            }

            // Store list in session to display in JSP
            HttpSession session = request.getSession();
            session.setAttribute("uploadedFaculty", uploadedFaculty);

            // Redirect back to view page
            response.sendRedirect("viewFaculty.jsp?uploaded=success");
        } else {
            request.setAttribute("error", "No file uploaded.");
            request.getRequestDispatcher("uploadFaculty.jsp").forward(request, response);
        }
    }
}
