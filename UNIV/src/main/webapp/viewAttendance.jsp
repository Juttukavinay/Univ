<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Attendance" %>

<%
    String role = (String) session.getAttribute("role");
    List<Attendance> attendanceList = (List<Attendance>) request.getAttribute("attendanceList");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View Attendance - Faculty</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
            font-family: 'Poppins', sans-serif;
            color: #212529;
            padding: 20px;
        }
        .container-box {
            background-color: white;
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 0 10px rgba(0,0,0,0.08);
        }
        h2 {
            font-weight: 600;
            color: #343a40;
        }
        .btn-back {
            background-color: #0d6efd;
            color: white;
            border: none;
            padding: 8px 14px;
            border-radius: 8px;
            text-decoration: none;
        }
        .btn-back:hover {
            background-color: #0b5ed7;
        }
        .table thead {
            background-color: #e9ecef;
            color: #495057;
        }
        .badge-present {
            background-color: #28a745;
        }
        .badge-absent {
            background-color: #dc3545;
        }
        .badge-subject {
            background-color: #6f42c1;
        }
        .badge-batch {
            background-color: #0dcaf0;
            color: #000;
        }
        .badge {
            padding: 6px 10px;
            border-radius: 8px;
            font-size: 0.85rem;
        }
        .search-bar input {
            width: 100%;
            max-width: 350px;
            padding: 8px 12px;
            border-radius: 6px;
            border: 1px solid #ced4da;
        }
        .no-data {
            text-align: center;
            color: #dc3545;
            font-size: 18px;
            margin-top: 20px;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="container-box">
        <div class="d-flex justify-content-between flex-wrap align-items-center mb-3">
            <h2>📋 Faculty Attendance Records</h2>
            <a href="hodDashboard" class="btn btn-back">⬅ Back to Dashboard</a>
        </div>

        <div class="search-bar mb-3">
            <input type="text" id="searchInput" class="form-control" placeholder="🔍 Search any field...">
        </div>

        <%
            if (attendanceList == null || attendanceList.isEmpty()) {
        %>
            <p class="no-data">🚫 No attendance records found.</p>
        <%
            } else {
        %>
            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle text-center" id="attendanceTable">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Batch</th>
                            <th>Subject</th>
                            <th>Student</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Attendance att : attendanceList) { %>
                            <tr>
                                <td><%= att.getDate() %></td>
                                <td><span class="badge badge-batch"><%= att.getBatch() != null ? att.getBatch() : "N/A" %></span></td>
                                <td><span class="badge badge-subject text-white"><%= att.getSubjectName() != null ? att.getSubjectName() : "N/A" %></span></td>
                                <td><%= att.getStudentName() %></td>
                                <td>
                                    <% if ("Present".equalsIgnoreCase(att.getStatus())) { %>
                                        <span class="badge badge-present">Present</span>
                                    <% } else { %>
                                        <span class="badge badge-absent">Absent</span>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <%
            }
        %>
    </div>
</div>

<!-- ✅ JS for Search Function -->
<script>
    document.getElementById("searchInput").addEventListener("input", function () {
        const filter = this.value.toLowerCase();
        const rows = document.querySelectorAll("#attendanceTable tbody tr");

        rows.forEach(row => {
            const rowText = row.innerText.toLowerCase();
            row.style.display = rowText.includes(filter) ? "" : "none";
        });
    });
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>
