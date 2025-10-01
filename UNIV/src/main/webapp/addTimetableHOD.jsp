<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.io.*, dao.DynamicDataDAO, model.Faculty" %>
<%
    Faculty hod = (Faculty) session.getAttribute("user");
    if (hod == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int deptId = hod.getDeptId();
    String deptName = hod.getDeptName();

    String jdbcURL = "jdbc:mysql://localhost:3306/university_db";
    String dbUser = "root";
    String dbPass = "Jvinay@2370";

    String ajax = request.getParameter("ajax");
    if ("years".equals(ajax)) {
        String batch = request.getParameter("batch");
        try (Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPass)) {
            // Ensure you have a method in DynamicDataDAO that writes directly to writer
            new DynamicDataDAO().getYears(conn, response.getWriter(), deptId, batch);
        } catch (Exception e) {
            // Log the exception for debugging
            e.printStackTrace();
            response.getWriter().println("<option value=''>Error loading years</option>");
        }
        return;
    }
    if ("semesters".equals(ajax)) {
        String batch = request.getParameter("batch");
        // Safely parse integer, handle NumberFormatException
        int year = -1; // Default invalid value
        try {
            year = Integer.parseInt(request.getParameter("year"));
        } catch (NumberFormatException e) {
            // Log this, or send an appropriate error response
            System.err.println("Invalid year parameter: " + request.getParameter("year"));
        }
        if (year != -1) {
            try (Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPass)) {
                new DynamicDataDAO().getSemesters(conn, response.getWriter(), deptId, batch, year);
            } catch (Exception e) {
                e.printStackTrace();
                response.getWriter().println("<option value=''>Error loading semesters</option>");
            }
        } else {
             response.getWriter().println("<option value=''>Invalid Year</option>");
        }
        return;
    }
    if ("subjects".equals(ajax)) {
        String batch = request.getParameter("batch");
        int year = -1;
        int semester = -1;
        try {
            year = Integer.parseInt(request.getParameter("year"));
            semester = Integer.parseInt(request.getParameter("semester"));
        } catch (NumberFormatException e) {
            System.err.println("Invalid year or semester parameter.");
        }
        if (year != -1 && semester != -1) {
            try (Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPass)) {
                new DynamicDataDAO().getSubjects(conn, response.getWriter(), deptId, batch, year, semester);
            } catch (Exception e) {
                e.printStackTrace();
                response.getWriter().println("<option value=''>Error loading subjects</option>");
            }
        } else {
            response.getWriter().println("<option value=''>Invalid Year or Semester</option>");
        }
        return;
    }
    if ("faculty".equals(ajax)) {
        try (Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPass)) {
            new DynamicDataDAO().getFaculty(conn, response.getWriter(), deptId);
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<option value=''>Error loading faculty</option>");
        }
        return;
    }

    StringWriter sw = new StringWriter();
    PrintWriter outWriter = new PrintWriter(sw);
    try (Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPass)) {
        new DynamicDataDAO().getBatches(conn, outWriter, deptId);
    } catch (Exception e) {
        e.printStackTrace();
        // Fallback for UI in case of error
        sw.append("<option value=''>Error loading batches</option>");
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>HOD Timetable Entry</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/themes/material_blue.css">

    <style>
        html, body {
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
            background-color: #f9f9f9;
        }

        .container {
            max-width: 700px;
            margin: 30px auto;
            padding: 25px;
            background-color: white;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }

        label {
            font-weight: bold;
            margin-top: 15px;
            display: block;
        }

        /* Apply Bootstrap form-control styling to Flatpickr inputs */
        .form-control {
            margin-top: 8px; /* Consistent spacing */
        }
        
        select, input[type="text"], button { /* Target text inputs for Flatpickr */
            margin-top: 8px;
        }

        .message {
            font-weight: bold;
            margin-top: 20px;
        }

        h3 {
            margin-bottom: 20px;
            text-align: center;
        }

        /* Adjust Flatpickr specific styling if needed */
        .flatpickr-calendar {
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
            border-radius: 8px;
            z-index: 1050; /* Ensure it's above other elements if needed */
        }
    </style>
    <script>
        function fetchYears() {
            const batch = document.getElementById("batch").value;
            if (batch) {
                fetch("addTimetableHOD.jsp?ajax=years&batch=" + encodeURIComponent(batch))
                    .then(res => res.text())
                    .then(data => {
                        document.getElementById("year").innerHTML = data;
                        document.getElementById("semester").innerHTML = "<option value=''>-- Select Semester --</option>";
                        document.getElementById("subject").innerHTML = "<option value=''>-- Select Subject --</option>";
                    })
                    .catch(error => {
                        console.error("Error fetching years:", error);
                        document.getElementById("year").innerHTML = "<option value=''>-- Error Loading Years --</option>";
                    });
            } else {
                 document.getElementById("year").innerHTML = "<option value=''>-- Select Batch First --</option>";
                 document.getElementById("semester").innerHTML = "<option value=''>-- Select Semester --</option>";
                 document.getElementById("subject").innerHTML = "<option value=''>-- Select Subject --</option>";
            }
        }

        function fetchSemesters() {
            const batch = document.getElementById("batch").value;
            const year = document.getElementById("year").value;
            if (batch && year) {
                fetch("addTimetableHOD.jsp?ajax=semesters&batch=" + encodeURIComponent(batch) + "&year=" + encodeURIComponent(year))
                    .then(res => res.text())
                    .then(data => {
                        document.getElementById("semester").innerHTML = data;
                        document.getElementById("subject").innerHTML = "<option value=''>-- Select Subject --</option>";
                    })
                    .catch(error => {
                        console.error("Error fetching semesters:", error);
                        document.getElementById("semester").innerHTML = "<option value=''>-- Error Loading Semesters --</option>";
                    });
            } else {
                document.getElementById("semester").innerHTML = "<option value=''>-- Select Year First --</option>";
                document.getElementById("subject").innerHTML = "<option value=''>-- Select Subject --</option>";
            }
        }

        function fetchSubjects() {
            const batch = document.getElementById("batch").value;
            const year = document.getElementById("year").value;
            const semester = document.getElementById("semester").value;
            if (batch && year && semester) {
                fetch("addTimetableHOD.jsp?ajax=subjects&batch=" + encodeURIComponent(batch) + "&year=" + encodeURIComponent(year) + "&semester=" + encodeURIComponent(semester))
                    .then(res => res.text())
                    .then(data => {
                        document.getElementById("subject").innerHTML = data;
                    })
                    .catch(error => {
                        console.error("Error fetching subjects:", error);
                        document.getElementById("subject").innerHTML = "<option value=''>-- Error Loading Subjects --</option>";
                    });
            } else {
                document.getElementById("subject").innerHTML = "<option value=''>-- Select Semester First --</option>";
            }
        }

        function fetchFaculty() {
            fetch("addTimetableHOD.jsp?ajax=faculty")
                .then(res => res.text())
                .then(data => {
                    document.getElementById("faculty").innerHTML = data;
                })
                .catch(error => {
                    console.error("Error fetching faculty:", error);
                    document.getElementById("faculty").innerHTML = "<option value=''>-- Error Loading Faculty --</option>";
                });
        }

        window.onload = function() {
            fetchFaculty(); // Load faculty on page load

            // Initialize Flatpickr for time inputs
            flatpickr("#startTime", {
                enableTime: true,
                noCalendar: true,
                dateFormat: "H:i:S", // Ensures HH:MM:SS format for backend consistency
                time_24hr: true,     // Use 24-hour format
                minuteIncrement: 1,  // Allows selection of every minute (e.g., 4:45, 4:50)
                // You can add defaultHour or defaultMinute if needed
                // defaultHour: 8,
                // defaultMinute: 0
            });

            flatpickr("#endTime", {
                enableTime: true,
                noCalendar: true,
                dateFormat: "H:i:S", // Ensures HH:MM:SS format for backend consistency
                time_24hr: true,     // Use 24-hour format
                minuteIncrement: 1,  // Allows selection of every minute
                // defaultHour: 9,
                // defaultMinute: 0
            });
        };
    </script>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <%
            String msg = request.getParameter("msg");
            String color = request.getParameter("color");
            if (msg != null && color != null) {
        %>
            <div class="alert" style="color:<%= color %>;">
                <%= msg %>
            </div>
        <%
            }
        %>

        <h3>Add Timetable Entry</h3>

        <form method="post" action="AddTimetableHODServlet">
            <label for="batch">Select Batch:</label>
            <select class="form-select" name="batch" id="batch" onchange="fetchYears()" required>
                <option value="">-- Select Batch --</option> <%-- Added a default option --%>
                <%= sw.toString() %>
            </select>

            <label for="year">Select Year:</label>
            <select class="form-select" name="year" id="year" onchange="fetchSemesters()" required>
                <option value="">-- Select Year --</option>
            </select>

            <label for="semester">Select Semester:</label>
            <select class="form-select" name="semester" id="semester" onchange="fetchSubjects()" required>
                <option value="">-- Select Semester --</option>
            </select>

            <label for="subject">Select Subject:</label>
            <select class="form-select" name="subject" id="subject" required>
                <option value="">-- Select Subject --</option>
            </select>

            <label for="faculty">Select Faculty:</label>
            <select class="form-select" name="faculty" id="faculty" required>
                <option value="">Loading...</option> <%-- Changed to value="" for better handling --%>
            </select>

            <label for="day">Select Day:</label>
            <select class="form-select" name="day" id="day" required>
                <option value="">-- Select Day --</option>
                <option>Monday</option><option>Tuesday</option><option>Wednesday</option>
                <option>Thursday</option><option>Friday</option><option>Saturday</option>
            </select>

            <label for="roomNo">Room No:</label>
            <input type="text" class="form-control" name="roomNo" id="roomNo" required>

            <%-- UPDATED: Replaced dropdowns with text inputs for Flatpickr --%>
            <label for="startTime">Start Time:</label>
            <input type="text" class="form-control" name="startTime" id="startTime" placeholder="Select Start Time" required>

            <label for="endTime">End Time:</label>
            <input type="text" class="form-control" name="endTime" id="endTime" placeholder="Select End Time" required>

            <button type="submit" class="btn btn-primary mt-4 w-100">Add Timetable</button>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>