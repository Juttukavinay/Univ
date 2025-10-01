<%@ page import="java.sql.*, java.util.*, model.Faculty, model.Department, util.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String role = user.getRole();
    int deptId = user.getDeptId();
    String deptName = "";
    try {
        deptName = dao.FacultyDAO.getDeptNameById(deptId);
    } catch (Exception e) {
        deptName = "Unknown";
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Subject</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: #f9f9fa;
        }
        .form-section {
            background: #fff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 0 12px rgba(0,0,0,0.08);
        }
        label {
            font-weight: 500;
        }
        .form-heading {
            font-size: 1.5rem;
            margin-bottom: 20px;
            font-weight: bold;
            color: #333;
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <% String success = request.getParameter("success");
               String error = request.getParameter("error");
               if ("1".equals(success)) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    ✅ Subject added successfully.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } else if ("1".equals(error)) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    ❌ Failed to add subject. Please try again.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <div class="form-section">
                <div class="form-heading">➕ Add New Subject</div>

                <form action="addSubject" method="POST">
                    <div class="mb-3">
                        <label for="courseCode">📘 Course Code</label>
                        <input type="text" class="form-control" id="courseCode" name="courseCode" required placeholder="e.g., CSE101">
                    </div>

                    <div class="mb-3">
                        <label for="courseTitle">📖 Course Title</label>
                        <input type="text" class="form-control" id="courseTitle" name="courseTitle" required placeholder="e.g., Data Structures">
                    </div>

                    <% if ("Admin".equals(role)) { %>
                    <div class="mb-3">
                        <label for="deptId">🏛️ Department</label>
                        <select class="form-select" id="deptId" name="deptId" required>
                            <option value="">-- Select Department --</option>
                            <%
                                try {
                                    Connection conn = DBUtil.getConnection();
                                    String sql = "SELECT dept_id, dept_name FROM Departments";
                                    PreparedStatement ps = conn.prepareStatement(sql);
                                    ResultSet rs = ps.executeQuery();
                                    while (rs.next()) {
                            %>
                                <option value="<%= rs.getInt("dept_id") %>"><%= rs.getString("dept_name") %></option>
                            <%
                                    }
                                    rs.close(); ps.close(); conn.close();
                                } catch (Exception e) {
                                    out.println("<option disabled>Error loading departments</option>");
                                }
                            %>
                        </select>
                    </div>
                    <% } else { %>
                        <input type="hidden" name="deptId" value="<%= deptId %>">
                    <% } %>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="batch">🎓 Batch</label>
                            <input type="text" class="form-control" id="batch" name="batch" required placeholder="e.g., 2022">
                        </div>

                        <div class="col-md-3 mb-3">
                            <label for="year">📅 Year</label>
                            <input type="number" class="form-control" id="year" name="year" min="1" max="4" required>
                        </div>

                        <div class="col-md-3 mb-3">
                            <label for="semester">🗓️ Semester</label>
                            <input type="number" class="form-control" id="semester" name="semester" min="1" max="2" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label for="lectureHours">📚 Lecture Hours</label>
                            <input type="number" class="form-control" id="lectureHours" name="lectureHours" required>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label for="tutorialHours">✏️ Tutorial Hours</label>
                            <input type="number" class="form-control" id="tutorialHours" name="tutorialHours" required>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label for="practicalHours">🧪 Practical Hours</label>
                            <input type="number" class="form-control" id="practicalHours" name="practicalHours" required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label for="credits">🏆 Credits</label>
                        <input type="number" step="0.1" class="form-control" id="credits" name="credits" required>
                    </div>

                    <div class="mb-4">
                        <label for="category">📂 Category</label>
                        <input type="text" class="form-control" id="category" name="category" required placeholder="e.g., Core / Elective">
                    </div>

                    <div class="text-end">
                        <button type="submit" class="btn btn-success btn-lg px-4">✅ Add Subject</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>
