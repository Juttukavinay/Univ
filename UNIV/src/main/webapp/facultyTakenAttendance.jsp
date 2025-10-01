<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Attendance" %>

<%
    List<Attendance> attendanceList = (List<Attendance>) request.getAttribute("attendanceList");
    Boolean isFaculty = (Boolean) request.getAttribute("isFaculty");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Attendance Records</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <style>
        body {
            background-color: var(--bg-color);
            color: var(--text-color);
            transition: all 0.3s ease;
        }

        :root {
            --bg-color: #f9f9f9;
            --text-color: #222;
            --card-color: #fff;
            --border-color: #ddd;
        }

        .dark-mode {
            --bg-color: #121212;
            --text-color: #f0f0f0;
            --card-color: #1e1e1e;
            --border-color: #333;
        }

        .card {
            background-color: var(--card-color);
            border: 1px solid var(--border-color);
        }

        .table {
            color: var(--text-color);
        }

        .theme-toggle {
            position: absolute;
            top: 15px;
            right: 20px;
        }

        .toast-message {
            position: fixed;
            bottom: 20px;
            right: 20px;
            z-index: 9999;
        }
    </style>
</head>
<body>
<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2>📋 Attendance Taken by Me</h2>
        <button class="btn btn-outline-secondary theme-toggle" onclick="toggleTheme()">🌓 Toggle Theme</button>
    </div>

    <% if (attendanceList != null && !attendanceList.isEmpty()) { %>
        <div class="card p-3 shadow-sm mb-4">
            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Date</th>
                            <th>Batch</th>
                            <th>Year</th>
                            <th>Semester</th>
                            <th>Subject</th>
                            <th>Period</th>
                            <th>Start Time</th>
                            <th>End Time</th>
                            <th>Marked</th>
                            <th>Present</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Attendance a : attendanceList) { %>
                        <tr>
                            <td><%= a.getDate() %></td>
                            <td><%= a.getBatch() %></td>
                            <td><%= a.getYear() %></td>
                            <td><%= a.getSemester() %></td>
                            <td><%= a.getSubjectName() %></td>
                           
                            <td><%= a.getStartTime() %></td>
                            <td><%= a.getEndTime() %></td>
                            <td><%= a.getTotalStudents() %></td>
                            <td><%= a.getTotalPresent() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    <% } else { %>
        <div class="alert alert-info">
            No attendance records found. You haven’t taken any attendance yet.
        </div>
    <% } %>

</div>

<!-- Optional Toast Message Example -->
<div class="toast-message alert alert-success d-none" id="toastMsg">
    Loaded attendance records successfully!
</div>

<script>
    function toggleTheme() {
        document.body.classList.toggle('dark-mode');
    }

    // Example toast feedback on load
    window.addEventListener("DOMContentLoaded", () => {
        const toast = document.getElementById('toastMsg');
        toast.classList.remove('d-none');
        setTimeout(() => toast.classList.add('d-none'), 3000);
    });
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>
