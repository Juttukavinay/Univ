<%@ page import="model.Student" %>
<%@ page import="dao.DepartmentDAO" %>
<%@ page import="model.Department" %>
<%@ page import="java.util.List" %>

<%
    Student s = (Student) request.getAttribute("student");
    if (s == null) {
        response.sendRedirect("students.jsp");
        return;
    }

    List<Department> departments = new DepartmentDAO().getAllDepartments();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Student</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>

<div class="container mt-5">
    <h2 class="mb-4">Edit Student</h2>
    <form action="UpdateStudentServlet" method="post">
        <input type="hidden" name="studentId" value="<%= s.getStudentId() %>">
        <div class="mb-3">
            <label>Roll No</label>
            <input type="text" name="rollNo" class="form-control" value="<%= s.getRollNo() %>" required>
        </div>
        <div class="mb-3">
            <label>Name</label>
            <input type="text" name="studentName" class="form-control" value="<%= s.getStudentName() %>" required>
        </div>
        <div class="mb-3">
            <label>Email</label>
            <input type="email" name="email" class="form-control" value="<%= s.getEmail() %>">
        </div>
        <div class="mb-3">
            <label>Department</label>
            <select name="deptId" class="form-control" required>
                <option disabled>Select Department</option>
                <% for (Department d : departments) { %>
                    <option value="<%= d.getDeptId() %>" <%= (d.getDeptId() == s.getDeptId()) ? "selected" : "" %>><%= d.getDeptName() %></option>
                <% } %>
            </select>
        </div>
        <div class="mb-3">
            <label>Batch</label>
            <input type="text" name="batch" class="form-control" value="<%= s.getBatch() %>" required>
        </div>
        <div class="mb-3">
            <label>Year</label>
            <input type="number" name="year" class="form-control" min="1" max="4" value="<%= s.getYear() %>" required>
        </div>
        <div class="mb-3">
            <label>Semester</label>
            <input type="number" name="semester" class="form-control" min="1" max="2" value="<%= s.getSemester() %>" required>
        </div>
        <button type="submit" class="btn btn-primary">Update Student</button>
        <a href="students.jsp" class="btn btn-secondary">Cancel</a>
    </form>
</div>

</body>
<jsp:include page="/footer.jsp"/>
</html>
