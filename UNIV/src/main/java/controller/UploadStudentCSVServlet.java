package controller;

import dao.StudentDAO;
import model.Student;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/UploadStudentCSVServlet")
@MultipartConfig
public class UploadStudentCSVServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Part filePart = request.getPart("file");
        if (filePart == null || filePart.getSize() == 0) {
            response.getWriter().write("No CSV file uploaded.");
            return;
        }

        List<Student> students = new ArrayList<>();

        try (BufferedReader reader = new BufferedReader(new InputStreamReader(filePart.getInputStream()))) {
            String line;
            boolean isFirstLine = true;

            while ((line = reader.readLine()) != null) {
                if (isFirstLine) {
                    isFirstLine = false; // skip header
                    continue;
                }

                String[] fields = line.split(",", -1); // allow empty values
                if (fields.length < 7) continue;

                String rollNo = fields[0].trim();
                String studentName = fields[1].trim();
                String email = fields[2].trim();
                int deptId = Integer.parseInt(fields[3].trim());
                String batch = fields[4].trim();
                int year = Integer.parseInt(fields[5].trim());
                int semester = Integer.parseInt(fields[6].trim());

                Student s = new Student();
                s.setRollNo(rollNo);
                s.setStudentName(studentName);
                s.setEmail(email);
                s.setDeptId(deptId);
                s.setBatch(batch);
                s.setYear(year);
                s.setSemester(semester);

                students.add(s);
            }

            int insertedCount = StudentDAO.insertStudentsBulk(students);
            response.getWriter().write("Uploaded successfully! Total records inserted: " + insertedCount);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error processing CSV: " + e.getMessage());
        }
    }
}