<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Faculty, model.Timetable, java.util.*" %>
<%@ page session="true" %>
<%
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null || !"HOD".equals(user.getRole())) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    List<Timetable> todaysClasses = (List<Timetable>) request.getAttribute("todaysClasses");
    Map<String, List<Timetable>> weeklyTimetable = (Map<String, List<Timetable>>) request.getAttribute("weeklyTimetable");
    String deptName = (String) request.getAttribute("deptName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>HOD Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .dashboard-header {
            background-color: #fff;
            padding: 20px;
            border-bottom: 1px solid #e9ecef;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .dashboard-header h2 {
            margin: 0;
            color: #28a745;
        }
        #clock {
            font-size: 1.1rem;
            color: #6c757d;
        }
        .card {
            border: none;
            margin-bottom: 30px;
            box-shadow: 0 0.125rem 0.25rem rgba(0,0,0,.075);
        }
        .card-header {
            background-color: #f2f2f2;
            font-weight: bold;
        }
        .accordion-button:focus {
            box-shadow: none;
        }
        .list-group-item {
            background-color: #e9f5ff;
            border-color: #cce5ff;
        }
    </style>
</head>
<body>
<jsp:include page="navbar.jsp" />

<div class="container-fluid">
    <div class="dashboard-header">
        <h2>Welcome, <%= user.getFacultyName() %> (HOD, <%= deptName %>)</h2>
        <div id="clock"></div>
    </div>
</div>

<div class="container mt-4">
    <p class="lead text-muted">Here's an overview of your assigned classes and the weekly timetable.</p>

    <!-- Today's Classes Section -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            Today's Classes <i class="fas fa-calendar-day"></i>
        </div>
        <div class="card-body">
            <% if (todaysClasses == null || todaysClasses.isEmpty()) { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i> No classes assigned for today.
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover table-striped">
                        <thead class="table-light">
                        <tr>
                            <th>Time</th>
                            <th>Batch</th>
                            <th>Subject</th>
                            <th>Room</th>
                            <th class="text-center">Action</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% for (Timetable t : todaysClasses) { %>
                            <tr>
                                <td><%= t.getStartTime() %> - <%= t.getEndTime() %></td>
                                <td><span class="badge bg-primary"><%= t.getBatch() %></span></td>
                                <td><%= t.getCourseTitle() %></td>
                                <td><span class="badge bg-secondary"><%= t.getRoomNo() %></span></td>
                                <td class="text-center">
                                    <form action="MarkAttendanceServlet" method="post">
                                        <input type="hidden" name="timetableId" value="<%= t.getTimetableId() %>"/>
                                        <button class="btn btn-sm btn-success">
                                            <i class="fas fa-clipboard-check me-1"></i> Mark Attendance
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

    <!-- Weekly Timetable Section -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            Weekly Timetable <i class="fas fa-calendar-alt"></i>
        </div>
        <div class="card-body">
            <% if (weeklyTimetable == null || weeklyTimetable.isEmpty()) { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i> No weekly timetable information available.
                </div>
            <% } else { 
                List<String> sortedDays = new ArrayList<>(weeklyTimetable.keySet());
                List<String> dayOrder = Arrays.asList("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday");
                sortedDays.sort(Comparator.comparingInt(dayOrder::indexOf));
            %>
                <div class="accordion" id="weeklyAccordion">
                    <% int index = 0;
                    for (String day : sortedDays) {
                        List<Timetable> list = weeklyTimetable.get(day);
                        if (list != null && !list.isEmpty()) {
                    %>
                    <div class="accordion-item">
                        <h2 class="accordion-header" id="heading<%= index %>">
                            <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                                    data-bs-target="#collapse<%= index %>" aria-expanded="false" aria-controls="collapse<%= index %>">
                                <%= day %>
                            </button>
                        </h2>
                        <div id="collapse<%= index %>" class="accordion-collapse collapse"
                             aria-labelledby="heading<%= index %>" data-bs-parent="#weeklyAccordion">
                            <div class="accordion-body p-0">
                                <ul class="list-group list-group-flush">
                                    <% for (Timetable t : list) { %>
                                        <li class="list-group-item d-flex justify-content-between align-items-center">
                                            <div>
                                                <strong><%= t.getStartTime() %> - <%= t.getEndTime() %></strong><br>
                                                <small class="text-muted"><%= t.getBatch() %> - <%= t.getCourseTitle() %></small>
                                            </div>
                                            <span class="badge bg-info text-dark">
                                                <i class="fas fa-door-open me-1"></i> Room <%= t.getRoomNo() %>
                                            </span>
                                        </li>
                                    <% } %>
                                </ul>
                            </div>
                        </div>
                    </div>
                    <% index++; } } %>
                </div>
            <% } %>
        </div>
    </div>
</div>

<!-- Bootstrap JS & Clock Script -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function updateClock() {
        const now = new Date();
        document.getElementById("clock").innerText = 
            now.toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }) + 
            ' ' + now.toLocaleTimeString();
    }
    setInterval(updateClock, 1000);
    updateClock();
</script>
</body>
<jsp:include page="/footer.jsp"/>
</html>
