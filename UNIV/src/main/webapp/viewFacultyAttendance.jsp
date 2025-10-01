<%@ page import="java.util.*, model.Attendance" %>
<%@ page session="true" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Faculty, model.Department" %>
<%
    List<Attendance> attendanceList = (List<Attendance>) request.getAttribute("attendanceList");
    Faculty faculty = (Faculty) session.getAttribute("user");

    if (faculty == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Marked Attendance</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.4/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/buttons/2.3.6/css/buttons.bootstrap5.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #f8f9fa;
        }
        .container.main-content-area {
            margin-top: 4.5rem;
        }
        h3 {
            color: #007bff;
            margin-bottom: 25px;
            font-weight: 600;
        }
        .alert {
            margin-top: 20px;
        }
        .card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        }
        .card-title {
            color: #343a40;
            font-weight: 600;
            margin-bottom: 15px;
        }
        .table-responsive {
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
        }
        .table thead {
            background-color: #007bff;
            color: white;
        }
        .table-hover tbody tr:hover {
            background-color: #e9f5ff;
        }
        .form-select {
            border-radius: 8px;
        }
    </style>
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="container main-content-area">
    <h3 class="mb-3">Attendance Marked by <%= faculty.getFacultyName() %></h3>

    <% if (attendanceList == null || attendanceList.isEmpty()) { %>
        <div class="alert alert-warning">No attendance records found.</div>
    <% } else { %>

        <div class="row mb-3">
            <div class="col-md-4">
                <label for="subjectFilter" class="form-label">Filter by Subject:</label>
                <select id="subjectFilter" class="form-select">
                    <option value="">All Subjects</option>
                    <% Set<String> subjects = new HashSet<>();
                       for (Attendance a : attendanceList) subjects.add(a.getSubjectName());
                       for (String subject : subjects) { %>
                        <option value="<%= subject %>"><%= subject %></option>
                    <% } %>
                </select>
            </div>
        </div>

        <div class="table-responsive">
            <table id="attendanceTable" class="table table-bordered table-hover">
                <thead class="table-light">
                <tr>
                    <th>Date</th>
                    <th>Batch</th>
                    <th>Subject</th>
                    <th>Total Students</th>
                    <th>Present</th>
                    <th>Absent</th>
                    <th>Percentage</th>
                </tr>
                </thead>
                <tbody>
                <% for (Attendance a : attendanceList) {
                    int absent = a.getTotalStudents() - a.getPresentCount();
                    int percent = (a.getTotalStudents() > 0) ? (int) ((a.getPresentCount() * 100.0f) / a.getTotalStudents()) : 0;
                %>
                    <tr>
                        <td><%= a.getDate() %></td>
                        <td><%= a.getBatch() %></td>
                        <td><%= a.getSubjectName() %></td>
                        <td><%= a.getTotalStudents() %></td>
                        <td><%= a.getPresentCount() %></td>
                        <td><%= absent %></td>
                        <td><%= percent %>%</td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>

        <div class="row mt-5">
            <div class="col-md-4 mb-4">
                <div class="card shadow-sm">
                    <div class="card-body text-center">
                        <h5 class="card-title">Overall Attendance</h5>
                        <canvas id="attendancePie" style="max-height: 250px;"></canvas>
                    </div>
                </div>
            </div>

            <div class="col-md-8 mb-4">
                <div class="card shadow-sm">
                    <div class="card-body">
                        <h5 class="card-title">Attendance by Date</h5>
                        <canvas id="attendanceBar" style="max-height: 250px;"></canvas>
                    </div>
                </div>
            </div>

            <!-- Toggle Dropdown -->
            <div class="col-12 text-end mt-3">
                <label class="form-label me-2 fw-semibold">Toggle Chart View:</label>
                <select id="chartViewSelector" class="form-select w-auto d-inline-block">
                    <option value="both" selected>Show Both</option>
                    <option value="pie">Only Pie</option>
                    <option value="bar">Only Bar</option>
                </select>
            </div>
        </div>
    <% } %>
</div>

<!-- JS Scripts -->
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.datatables.net/1.13.4/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.4/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.3.6/js/dataTables.buttons.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.3.6/js/buttons.bootstrap5.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jszip/3.10.1/jszip.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/pdfmake.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/vfs_fonts.js"></script>
<script src="https://cdn.datatables.net/buttons/2.3.6/js/buttons.html5.min.js"></script>
<script src="https://cdn.datatables.net/buttons/2.3.6/js/buttons.print.min.js"></script>

<script>
    $(document).ready(function () {
        const table = $('#attendanceTable').DataTable({
            dom: 'Bfrtip',
            buttons: ['csv', 'pdf']
        });

        $('#subjectFilter').on('change', function () {
            const val = $(this).val();
            table.column(2).search(val).draw();
        });

        <% if (attendanceList != null && !attendanceList.isEmpty()) { %>
        let totalStudentsOverall = 0;
        let presentStudentsOverall = 0;
        const dates = [];
        const presentCounts = [];

        <% for (Attendance a : attendanceList) { %>
            totalStudentsOverall += <%= a.getTotalStudents() %>;
            presentStudentsOverall += <%= a.getPresentCount() %>;
            dates.push('<%= a.getDate() %>');
            presentCounts.push(<%= a.getPresentCount() %>);
        <% } %>

        const absentStudentsOverall = totalStudentsOverall - presentStudentsOverall;

        const pieCtx = document.getElementById('attendancePie').getContext('2d');
        new Chart(pieCtx, {
            type: 'pie',
            data: {
                labels: ['Present', 'Absent'],
                datasets: [{
                    data: [presentStudentsOverall, absentStudentsOverall],
                    backgroundColor: ['#28a745', '#dc3545']
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false
            }
        });

        const barCtx = document.getElementById('attendanceBar').getContext('2d');
        new Chart(barCtx, {
            type: 'bar',
            data: {
                labels: dates,
                datasets: [{
                    label: 'Present Students',
                    backgroundColor: '#007bff',
                    data: presentCounts,
                    barThickness: 12
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                aspectRatio: 2,
                scales: {
                    x: {
                        title: {
                            display: true,
                            text: 'Date'
                        }
                    },
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Number of Students'
                        }
                    }
                },
                plugins: {
                    legend: {
                        display: true
                    }
                }
            }
        });

        // Chart view toggle
        $('#chartViewSelector').on('change', function () {
            const view = $(this).val();
            if (view === 'both') {
                $('#attendancePie').closest('.card').show();
                $('#attendanceBar').closest('.card').show();
            } else if (view === 'pie') {
                $('#attendancePie').closest('.card').show();
                $('#attendanceBar').closest('.card').hide();
            } else if (view === 'bar') {
                $('#attendancePie').closest('.card').hide();
                $('#attendanceBar').closest('.card').show();
            }
        });

        <% } %>
    });
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>
