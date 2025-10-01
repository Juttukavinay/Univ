<%@ page import="model.Faculty" %>
<%@ page import="dao.FacultyDAO" %>
<%@ page session="true" %>

<%
    // Retrieve the logged-in user (Admin or HOD)
    Faculty user = (Faculty) session.getAttribute("user");

    // If the user is not logged in or neither Admin nor HOD, redirect to login
    if (user == null || (!"Admin".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Retrieve the faculty details to be edited
    Faculty faculty = (Faculty) request.getAttribute("faculty");

    // If HOD, ensure they can only edit faculty in their department
    if ("HOD".equals(user.getRole()) && user.getDeptId() != faculty.getDeptId()) {
        response.sendRedirect("unauthorized.jsp"); // Or a suitable error page
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Faculty</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<jsp:include page="navbar.jsp" />

<div class="container py-5">
    <h2>Edit Faculty Member</h2>

    <% if (request.getAttribute("errorMessage") != null) { %>
        <div class="alert alert-danger">
            <%= request.getAttribute("errorMessage") %>
        </div>
    <% } %>

    <form action="EditFacultyServlet" method="post">
        <input type="hidden" name="facultyId" value="<%= faculty.getFacultyId() %>" />

        <div class="mb-3">
            <label for="name" class="form-label">Name</label>
            <input type="text" class="form-control" id="name" name="name" value="<%= faculty.getFacultyName() %>" required>
        </div>

        <div class="mb-3">
            <label for="email" class="form-label">Email</label>
            <input type="email" class="form-control" id="email" name="email" value="<%= faculty.getEmail() %>" required>
        </div>

        <div class="mb-3">
            <label for="role" class="form-label">Role</label>
            <input type="text" class="form-control" id="role" name="role" value="<%= faculty.getRole() %>" required>
        </div>

        <div class="mb-3">
            <label for="password" class="form-label">Password</label>
            <input type="password" class="form-control" id="password" name="password" value="<%= faculty.getPassword() %>" required>
        </div>

        <div class="mb-3">
            <label for="deptId" class="form-label">Department ID</label>
            <input type="text" class="form-control" id="deptId" name="deptId" value="<%= faculty.getDeptId() %>" required>
        </div>

        <button type="submit" class="btn btn-primary">Update Faculty</button>
    </form>

    <a href="viewFaculty.jsp" class="btn btn-secondary mt-3">Back to Faculty List</a>
</div>

</body>
<jsp:include page="/footer.jsp"/>
</html>
