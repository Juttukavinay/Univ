<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Attendance" %>

<%
    List<Attendance> batchSummary = (List<Attendance>) request.getAttribute("batchSummary");
    List<Attendance> subjectSummary = (List<Attendance>) request.getAttribute("subjectSummary");
    List<Attendance> facultySummary = (List<Attendance>) request.getAttribute("facultySummary");
%>

<!DOCTYPE html>
<html>
<head>
    <title>HOD Attendance Summary</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f5f7fa;
        }
        .card {
            margin-bottom: 2rem;
            border-radius: 1rem;
            box-shadow: 0 0.5rem 1rem rgba(0,0,0,0.1);
        }
        .table thead {
            background-color: #007bff;
            color: white;
        }
        .summary-title {
            font-weight: 600;
            margin-bottom: 1rem;
            color: #0d6efd;
        }
        .badge-present {
            background-color: #28a745;
        }
        .badge-absent {
            background-color: #dc3545;
        }
    </style>
</head>
<body>
<div class="container py-5">
    <h2 class="mb-4 text-center text-primary">Attendance Summary Dashboard</h2>

    <!-- Batch-wise Summary -->
    <div class="card p-4">
        <h4 class="summary-title">Batch-wise Attendance</h4>
        <div class="table-responsive">
            <table class="table table-striped table-hover align-middle">
                <thead>
                    <tr>
                        <th>Batch</th>
                        <th>Total Classes</th>
                        <th>Total Present</th>
                        <th>Total Absent</th>
                        <th>Attendance %</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (batchSummary != null && !batchSummary.isEmpty()) {
                        for (Attendance a : batchSummary) {
                            int totalClasses = a.getTotalClasses();
                            int present = a.getTotalPresent();
                            int absent = a.getTotalAbsent();
                            double percentage = (totalClasses > 0) ? (present * 100.0 / totalClasses) : 0;
                %>
                    <tr>
                        <td><%= a.getBatch() %></td>
                        <td><%= totalClasses %></td>
                        <td><span class="badge badge-present text-white px-2"><%= present %></span></td>
                        <td><span class="badge badge-absent text-white px-2"><%= absent %></span></td>
                        <td><%= String.format("%.2f", percentage) %>%</td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="5" class="text-center text-muted">No batch attendance data available.</td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Subject-wise Summary -->
    <div class="card p-4">
        <h4 class="summary-title">Subject-wise Attendance</h4>
        <div class="table-responsive">
            <table class="table table-striped table-hover align-middle">
                <thead>
                    <tr>
                        <th>Subject</th>
                        <th>Total Classes</th>
                        <th>Total Present</th>
                        <th>Total Absent</th>
                        <th>Attendance %</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (subjectSummary != null && !subjectSummary.isEmpty()) {
                        for (Attendance a : subjectSummary) {
                            int totalClasses = a.getTotalClasses();
                            int present = a.getTotalPresent();
                            int absent = a.getTotalAbsent();
                            double percentage = (totalClasses > 0) ? (present * 100.0 / totalClasses) : 0;
                %>
                    <tr>
                        <td><%= a.getSubjectName() %></td>
                        <td><%= totalClasses %></td>
                        <td><span class="badge badge-present text-white px-2"><%= present %></span></td>
                        <td><span class="badge badge-absent text-white px-2"><%= absent %></span></td>
                        <td><%= String.format("%.2f", percentage) %>%</td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="5" class="text-center text-muted">No subject attendance data available.</td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Faculty-wise Summary -->
    <div class="card p-4">
        <h4 class="summary-title">Faculty-wise Attendance</h4>
        <div class="table-responsive">
            <table class="table table-striped table-hover align-middle">
                <thead>
                    <tr>
                        <th>Faculty Name</th>
                        <th>Total Classes</th>
                        <th>Total Present</th>
                        <th>Total Absent</th>
                        <th>Attendance %</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (facultySummary != null && !facultySummary.isEmpty()) {
                        for (Attendance a : facultySummary) {
                            int totalClasses = a.getTotalClasses();
                            int present = a.getTotalPresent();
                            int absent = a.getTotalAbsent();
                            double percentage = (totalClasses > 0) ? (present * 100.0 / totalClasses) : 0;
                %>
                    <tr>
                        <td><%= a.getFacultyName() %></td>
                        <td><%= totalClasses %></td>
                        <td><span class="badge badge-present text-white px-2"><%= present %></span></td>
                        <td><span class="badge badge-absent text-white px-2"><%= absent %></span></td>
                        <td><%= String.format("%.2f", percentage) %>%</td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="5" class="text-center text-muted">No faculty attendance data available.</td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>
