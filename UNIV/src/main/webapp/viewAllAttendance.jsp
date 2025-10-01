<%@ page import="java.util.List" %>
<%@ page import="model.Attendance" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Attendance Summary Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            background: linear-gradient(to right, #f8f9fa, #e9ecef);
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        h2, h3 {
            font-weight: 700;
            color: #343a40;
        }

        .card {
            border-radius: 16px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08);
            backdrop-filter: blur(8px);
            background: rgba(255, 255, 255, 0.8);
        }

        .card-header {
            background: linear-gradient(to right, #007bff, #00b4d8);
            color: white;
            font-weight: 600;
            font-size: 1.05rem;
            border-top-left-radius: 16px;
            border-top-right-radius: 16px;
        }
        
        /* Specific header colors for HOD view */
        .card-header.hod-batch { background: linear-gradient(to right, #28a745, #218838); } /* Green */
        .card-header.hod-subject { background: linear-gradient(to right, #ffc107, #e0a800); } /* Yellow */
        .card-header.hod-faculty { background: linear-gradient(to right, #dc3545, #c82333); } /* Red */

        .table-hover tbody tr:hover {
            background-color: #f1f9ff;
        }

        .btn-outline-info {
            border-radius: 20px;
        }

        .modal-content {
            border-radius: 16px;
        }

        .chart-container {
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            justify-content: center;
            padding: 1rem;
        }

        .chart-box {
            flex: 1 1 300px;
            background: rgba(255, 255, 255, 0.85);
            border-radius: 12px;
            padding: 1rem;
            box-shadow: 0 6px 12px rgba(0, 0, 0, 0.05);
        }

        canvas {
            max-width: 100%;
            height: 220px !important;
        }

        .table th, .table td {
            vertical-align: middle !important;
        }
    </style>
</head>
<body>
<%-- Including the navbar --%>
<%@ include file="navbar.jsp" %>

<div class="container mt-5">
    <h2 class="text-center mb-4">📊 Attendance Summary Dashboard</h2>

    <%
        // Retrieve attributes from the request
        Boolean isAdmin = (Boolean) request.getAttribute("isAdmin");
        Boolean isHOD = (Boolean) request.getAttribute("isHOD");

        // Date formatter for consistent date display
        SimpleDateFormat dateFormatter = new SimpleDateFormat("yyyy-MM-dd");
        SimpleDateFormat timeFormatter = new SimpleDateFormat("HH:mm");
    %>

    <%-- Admin View: Displaying overall summaries --%>
    <% if (isAdmin != null && isAdmin) { %>
        <h3 class="text-center mb-4 text-primary">Institution-Wide Summaries (Admin View)</h3>
        
        <%-- Batch-wise Summary (Admin) --%>
        <div class="card mb-4">
            <div class="card-header bg-primary text-white">Batch-wise Attendance Summary (Overall)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Department</th><th>Batch</th><th>Semester</th><th>Date</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> batchSummary = (List<Attendance>) request.getAttribute("batchSummary");
                            if (batchSummary != null && !batchSummary.isEmpty()) {
                                for (Attendance a : batchSummary) {
                        %>
                                    <tr>
                                        <td><%= a.getDeptName() %></td>
                                        <td><%= a.getBatch() %></td>
                                        <td><%= a.getSemester() %></td>
                                        <td><%= dateFormatter.format(a.getDate()) %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Batch: <%= a.getDeptName() %> - <%= a.getBatch() %> (Sem <%= a.getSemester() %>) on <%= dateFormatter.format(a.getDate()) %>', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="7" class="text-center">No overall batch-wise summary found.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Subject-wise Summary (Admin) --%>
        <div class="card mb-4">
            <div class="card-header bg-success text-white">Subject-wise Attendance Summary (Overall)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Department</th><th>Subject</th><th>Date</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> subjectSummary = (List<Attendance>) request.getAttribute("subjectSummary");
                            if (subjectSummary != null && !subjectSummary.isEmpty()) {
                                for (Attendance a : subjectSummary) {
                        %>
                                    <tr>
                                        <td><%= a.getDeptName() %></td>
                                        <td><%= a.getSubjectName() %></td>
                                        <td><%= dateFormatter.format(a.getDate()) %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Subject: <%= a.getDeptName() %> - <%= a.getSubjectName() %> on <%= dateFormatter.format(a.getDate()) %>', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="6" class="text-center">No overall subject-wise summary found.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Faculty-wise Summary (Admin) --%>
        <div class="card mb-4">
            <div class="card-header bg-warning text-white">Faculty-wise Attendance Summary (Overall)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Department</th><th>Faculty</th><th>Date</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> facultySummary = (List<Attendance>) request.getAttribute("facultySummary");
                            if (facultySummary != null && !facultySummary.isEmpty()) {
                                for (Attendance a : facultySummary) {
                        %>
                                    <tr>
                                        <td><%= a.getDeptName() %></td>
                                        <td><%= a.getFacultyName() %></td>
                                        <td><%= dateFormatter.format(a.getDate()) %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Faculty: <%= a.getDeptName() %> - <%= a.getFacultyName() %> on <%= dateFormatter.format(a.getDate()) %>', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="6" class="text-center">No overall faculty-wise summary found.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
        
        <%-- Detailed Attendance Records (Admin) --%>
        <div class="card mb-4">
            <div class="card-header bg-info text-white">Detailed Attendance Records (Overall Class Instances)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Department</th>
                            <th>Batch</th>
                            <th>Subject</th>
                            <th>Faculty</th>
                            <th>Date</th>
                            <th>Time</th>
                            <th>Marked Students</th>
                            <th>Present Students</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> detailedAttendanceRecords = (List<Attendance>) request.getAttribute("detailedAttendanceRecords");
                            if (detailedAttendanceRecords != null && !detailedAttendanceRecords.isEmpty()) {
                                for (Attendance a : detailedAttendanceRecords) {
                        %>
                                    <tr>
                                        <td><%= a.getDeptName() %></td>
                                        <td><%= a.getBatch() %></td>
                                        <td><%= a.getSubjectName() %></td>
                                        <td><%= a.getFacultyName() %></td>
                                        <td><%= dateFormatter.format(a.getDate()) %></td>
                                        <td><%= timeFormatter.format(a.getStartTime()) %> - <%= timeFormatter.format(a.getEndTime()) %></td>
                                        <td><%= a.getTotalStudents() %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="8" class="text-center">No detailed attendance records found.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

    <% } %>

    <%-- HOD View: Displaying department-specific summaries --%>
    <% if (isHOD != null && isHOD) { %>
        <h3 class="text-center mb-4 text-success">Departmental Summaries (HOD View)</h3>

        <%-- Batch-wise Summary (HOD) --%>
        <div class="card mb-4">
            <div class="card-header hod-batch text-white">Batch-wise Attendance Summary (Your Department)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Batch</th><th>Semester</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> hodBatchSummary = (List<Attendance>) request.getAttribute("batchSummary"); // Use the same attribute name
                            if (hodBatchSummary != null && !hodBatchSummary.isEmpty()) {
                                for (Attendance a : hodBatchSummary) {
                        %>
                                    <tr>
                                        <td><%= a.getBatch() %></td>
                                        <td><%= a.getSemester() %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Batch: <%= a.getBatch() %> (Sem <%= a.getSemester() %>)', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="5" class="text-center">No batch-wise summary found for your department.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Subject-wise Summary (HOD) --%>
        <div class="card mb-4">
            <div class="card-header hod-subject text-white">Subject-wise Attendance Summary (Your Department)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Subject</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> hodSubjectSummary = (List<Attendance>) request.getAttribute("subjectSummary"); // Use the same attribute name
                            if (hodSubjectSummary != null && !hodSubjectSummary.isEmpty()) {
                                for (Attendance a : hodSubjectSummary) {
                        %>
                                    <tr>
                                        <td><%= a.getSubjectName() %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Subject: <%= a.getSubjectName() %>', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="4" class="text-center">No subject-wise summary found for your department.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Faculty-wise Summary (HOD) --%>
        <div class="card mb-4">
            <div class="card-header hod-faculty text-white">Faculty-wise Attendance Summary (Your Department)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Faculty</th><th>Present</th><th>Absent</th><th>Stats</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> hodFacultySummary = (List<Attendance>) request.getAttribute("facultySummary"); // Use the same attribute name
                            if (hodFacultySummary != null && !hodFacultySummary.isEmpty()) {
                                for (Attendance a : hodFacultySummary) {
                        %>
                                    <tr>
                                        <td><%= a.getFacultyName() %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                        <td><%= a.getTotalAbsent() %></td>
                                        <td>
                                            <button class="btn btn-outline-info btn-sm"
                                                    onclick="showStatsModal('Faculty: <%= a.getFacultyName() %>', <%= a.getTotalPresent() %>, <%= a.getTotalAbsent() %>)">
                                                📈 View Stats
                                            </button>
                                        </td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="4" class="text-center">No faculty-wise summary found for your department.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- Detailed Attendance Records (HOD) --%>
        <div class="card mb-4">
            <div class="card-header bg-info text-white">Detailed Attendance Records (Your Department)</div>
            <div class="card-body table-responsive">
                <table class="table table-hover table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Batch</th>
                            <th>Subject</th>
                            <th>Faculty</th>
                            <th>Date</th>
                            <th>Time</th>
                            <th>Marked Students</th>
                            <th>Present Students</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Attendance> hodDetailedAttendanceRecords = (List<Attendance>) request.getAttribute("detailedAttendanceRecords"); // Use the same attribute name
                            if (hodDetailedAttendanceRecords != null && !hodDetailedAttendanceRecords.isEmpty()) {
                                for (Attendance a : hodDetailedAttendanceRecords) {
                        %>
                                    <tr>
                                        <td><%= a.getBatch() %></td>
                                        <td><%= a.getSubjectName() %></td>
                                        <td><%= a.getFacultyName() %></td>
                                        <td><%= dateFormatter.format(a.getDate()) %></td>
                                        <td><%= timeFormatter.format(a.getStartTime()) %> - <%= timeFormatter.format(a.getEndTime()) %></td>
                                        <td><%= a.getTotalStudents() %></td>
                                        <td><%= a.getTotalPresent() %></td>
                                    </tr>
                        <%
                                }
                            } else {
                        %>
                                <tr><td colspan="7" class="text-center">No detailed attendance records found for your department.</td></tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    <% } %>

</div>

<div class="modal fade" id="statsModal" tabindex="-1" aria-labelledby="statsModalLabel" aria-hidden="true">
  <div class="modal-dialog modal-xl modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header bg-info text-white">
        <h5 class="modal-title" id="statsModalLabel">📊 Attendance Statistics</h5>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <div class="chart-container">
            <div class="chart-box">
                <canvas id="pieChart"></canvas>
            </div>
            <div class="chart-box">
                <canvas id="barChart"></canvas>
            </div>
            <div class="chart-box">
                <canvas id="lineChart"></canvas>
            </div>
        </div>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    let pieChart, barChart, lineChart;

    function showStatsModal(title, present, absent) {
        const labels = ['Present', 'Absent'];
        const data = [present, absent];
        const colors = ['#0d6efd', '#ffc107']; // Bootstrap primary and warning colors

        const options = {
            responsive: true,
            plugins: {
                title: {
                    display: true,
                    text: title,
                    font: {
                        size: 18,
                        weight: 'bold'
                    }
                },
                legend: {
                    display: true,
                    position: 'bottom'
                }
            },
            // Maintain aspect ratio for better display
            maintainAspectRatio: false
        };

        // Destroy existing charts before creating new ones
        if (pieChart) pieChart.destroy();
        if (barChart) barChart.destroy();
        if (lineChart) lineChart.destroy();

        pieChart = new Chart(document.getElementById('pieChart'), {
            type: 'pie',
            data: {
                labels: labels,
                datasets: [{ data: data, backgroundColor: colors }]
            },
            options: {...options, aspectRatio: 1} // Pie charts often look better with 1:1 aspect ratio
        });

        barChart = new Chart(document.getElementById('barChart'), {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Count',
                    data: data,
                    backgroundColor: colors
                }]
            },
            options
        });

        lineChart = new Chart(document.getElementById('lineChart'), {
            type: 'line',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Trend',
                    data: data,
                    fill: false,
                    borderColor: '#198754', // Bootstrap success color
                    backgroundColor: '#198754',
                    tension: 0.4
                }]
            },
            options
        });

        new bootstrap.Modal(document.getElementById('statsModal')).show();
    }
</script>
</body>
<jsp:include page="/footer.jsp"/>
</html>