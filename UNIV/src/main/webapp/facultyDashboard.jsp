<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Timetable, java.util.*, model.Faculty, java.text.SimpleDateFormat" %>
<%@ page session="true" %>

<%--
    IMPORTANT: We are including navbar.jsp first.
    It is ASSUMED that navbar.jsp will handle:
    1. Session check for 'user'.
    2. Redirection if 'user' is null or unauthorized.
    3. Declaration and initialization of the 'user' variable for this page's scope.

    Therefore, DO NOT redeclare 'user' (or role, deptId, deptName) here.
    They should already be available after the include.
--%>
<%@ include file="navbar.jsp" %>

<%
    // Ensure 'user' is available after the include from navbar.jsp.
    // If navbar.jsp *doesn't* handle redirection for null user,
    // you might still need a check here, but based on your request,
    // we're assuming navbar.jsp makes 'user' available and performs necessary checks.

    // If 'user' is null at this point, it means navbar.jsp either didn't set it,
    // or didn't redirect. You might get a NullPointerException if user is used below.
    // However, given your constraint, we proceed assuming 'user' is valid due to navbar.jsp.

    // Variables for dashboard content, assuming 'user' is now available.
    Map<String, Map<String, Timetable>> weeklyGrid = (Map<String, Map<String, Timetable>>) request.getAttribute("weeklyGrid");
    List<Timetable> todayTimetable = (List<Timetable>) request.getAttribute("todayTimetable");

    // For consistent time formatting
    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Faculty Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%-- Bootstrap CSS and FontAwesome are typically included once in navbar.jsp. --%>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            background: #f8f9fa;
            font-family: 'Poppins', sans-serif;
        }
        #clock {
            position: fixed;
            top: 10px;
            right: 20px;
            font-size: 0.95rem;
            color: #6c757d;
            background-color: rgba(255, 255, 255, 0.8);
            padding: 5px 10px;
            border-radius: 8px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
            z-index: 1000;
        }
        .profile-card {
            background: linear-gradient(135deg, #ffffff 0%, #f0f8ff 100%);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 8px 25px rgba(0,0,0,0.08);
            padding: 30px;
            transition: all 0.3s ease;
        }
        .profile-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 30px rgba(0,0,0,0.12);
        }
        .profile-icon-container {
            width: 120px;
            height: 120px;
            background-color: #0d6efd;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 1.5rem;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
            flex-shrink: 0;
            border: 4px solid #fff;
            animation: pulse-border 2s infinite ease-in-out;
            position: relative;
            overflow: hidden;
        }
        .profile-icon-container i {
            font-size: 4.5rem;
            color: white;
            transition: transform 0.3s ease;
        }
        .profile-icon-container:hover i {
            transform: scale(1.05);
        }
        @keyframes pulse-border {
            0% { border-color: rgba(255, 255, 255, 0.7); box-shadow: 0 4px 15px rgba(0,0,0,0.2); }
            50% { border-color: rgba(255, 255, 255, 1); box-shadow: 0 4px 25px rgba(0,0,0,0.3); }
            100% { border-color: rgba(255, 255, 255, 0.7); box-shadow: 0 4px 15px rgba(0,0,0,0.2); }
        }
        .table th, .table td {
            vertical-align: middle;
            padding: 12px;
        }
        .section-title {
            margin-top: 40px;
            margin-bottom: 25px;
            padding-bottom: 12px;
            border-bottom: 2px solid #e9ecef;
            color: #0d6efd;
            font-weight: 600;
            position: relative;
        }
        .section-title::after {
            content: '';
            position: absolute;
            left: 0;
            bottom: -2px;
            width: 80px;
            height: 3px;
            background-color: #0d6efd;
            border-radius: 5px;
        }
        .badge {
            font-size: 0.8em;
            padding: 0.4em 0.8em;
            border-radius: 0.3rem;
        }
        .table-responsive {
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
        }
        .table thead {
            background: linear-gradient(to right, #0d6efd, #0056b3);
            color: white;
            font-weight: 600;
        }
        .table-hover tbody tr:hover {
            background-color: #e9f5ff;
        }
        .table-bordered {
            border-color: #e0e0e0;
        }
    </style>

    <script>
        function updateClock() {
            const now = new Date();
            const dateStr = now.toLocaleDateString(undefined, { weekday: 'long', year: 'numeric', month: 'short', day: 'numeric' });
            const timeStr = now.toLocaleTimeString();
            document.getElementById('clock').innerText = `${dateStr} | ${timeStr}`;
        }
        setInterval(updateClock, 1000);
        window.onload = updateClock;
    </script>
</head>
<body>

<%-- The content of navbar.jsp is inserted here at compile time. --%>
<%-- It is expected to handle user session and provide 'user' variable. --%>


<div id="clock"></div>

<div class="container mt-5">
    <div class="profile-card p-4 mb-4 d-flex flex-md-row flex-column align-items-center gap-4">
        <div class="profile-icon-container">
            <i class="fas fa-chalkboard-teacher"></i>
        </div>
        <div>
            <h4><%= user.getFacultyName() %></h4>
            <p class="mb-1">
                <span class="badge bg-primary">Faculty</span>
                <span class="badge bg-secondary">
                    <%
                        // This uses the user object which is assumed to be available from navbar.jsp.
                        try {
                            out.print(dao.FacultyDAO.getDeptNameById(user.getDeptId()));
                        } catch (Exception e) {
                            out.print("Unknown Department");
                            System.err.println("Error fetching department name in facultyDashboard.jsp: " + e.getMessage());
                        }
                    %>
                </span>
            </p>
            <p class="text-muted mb-1">ID: <%= user.getFacultyId() %></p>
            <a href="editFacultyProfile.jsp" class="btn btn-sm btn-outline-primary">Edit Profile</a>
        </div>
    </div>

    <h4 class="section-title">📅 Today's Timetable</h4>
    <div class="table-responsive mb-4">
        <table class="table table-hover table-bordered align-middle">
            <thead>
                <tr>
                    <th>Start</th>
                    <th>End</th>
                    <th>Subject ID</th>
                    <th>Title</th>
                    <th>Room</th>
                    <th>Attendance</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if (todayTimetable != null && !todayTimetable.isEmpty()) {
                        for (Timetable t : todayTimetable) {
                %>
                <tr>
                    <td><%= sdf.format(t.getStartTime()) %></td>
                    <td><%= sdf.format(t.getEndTime()) %></td>
                    <td><%= t.getSubjectId() %></td>
                    <td><%= t.getCourseTitle() %></td>
                    <td><%= t.getRoomNo() %></td>
                    <td>
                        <form action="MarkAttendanceServlet" method="post">
                            <input type="hidden" name="timetableId" value="<%= t.getTimetableId() %>" />
                            <button class="btn btn-sm btn-outline-success">Mark</button>
                        </form>
                    </td>
                </tr>
                <%
                        }
                    } else {
                %>
                <tr>
                    <td colspan="6" class="text-center text-muted">No classes today.</td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>

    <h4 class="section-title">📆 Weekly Timetable</h4>
    <div class="table-responsive mb-5">
        <table class="table table-bordered text-center">
            <thead>
                <tr>
                    <th>Day / Time</th>
                    <%
                        Set<String> allSlots = new TreeSet<>();
                        if (weeklyGrid != null) {
                            for (Map<String, Timetable> map : weeklyGrid.values()) {
                                if (map != null) {
                                    allSlots.addAll(map.keySet());
                                }
                            }
                        }
                        for (String slot : allSlots) {
                    %>
                    <th><%= slot %></th>
                    <% } %>
                </tr>
            </thead>
            <tbody>
                <%
                    List<String> daysOfWeek = List.of("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday");
                    for (String day : daysOfWeek) {
                        Map<String, Timetable> dayMap = (weeklyGrid != null) ? weeklyGrid.get(day) : null;
                %>
                <tr>
                    <th class="bg-light"><%= day %></th>
                    <%
                        for (String slot : allSlots) {
                            Timetable t = (dayMap != null) ? dayMap.get(slot) : null;
                    %>
                    <td>
                        <% if (t != null) { %>
                            <strong><%= t.getSubjectId() %></strong><br>
                            <%= t.getCourseTitle() %><br>
                            <small class="text-muted"><%= t.getFacultyName() %></small>
                        <% } else { %>
                            <span class="text-muted">-</span>
                        <% } %>
                    </td>
                    <% } %>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

<%-- Bootstrap JS bundle is included here. --%>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
<jsp:include page="/footer.jsp"/>
</html>