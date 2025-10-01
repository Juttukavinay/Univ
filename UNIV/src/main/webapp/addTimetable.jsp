<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Faculty" %>
<%@ page import="dao.DepartmentDAO" %>
<%
    // DO NOT CHANGE: Session check and backend logic as per user's request.
    // Assuming 'Faculty' is the correct model for the user session here
    // based on previous context, even if an admin is adding timetables.
    // If only admin can add, ensure your servlet redirects correctly or adjust this role check.
    model.Faculty user = (model.Faculty) session.getAttribute("user");
    // Example check (adjust according to your application's roles for this page)
    if (user == null) { // Or if (!"Admin".equals(user.getRole())) if only admins can access
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String status = request.getParameter("status");
    String msg = request.getParameter("msg");
    if (msg != null) {
        msg = java.net.URLDecoder.decode(msg, "UTF-8");
    }
    String errorMessage = (String) request.getAttribute("errorMessage");
    // errorMessage will be null if not set by servlet, which is fine for display
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Add Timetable Entry</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet" />

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/themes/material_blue.css">

    <style>
        /* --- Define CSS Variables for Consistency --- */
        :root {
            --primary-blue: #007bff; /* Standard Bootstrap Primary */
            --accent-blue: #0056b3; /* Darker blue for gradients/hover */
            --light-bg-start: #f0f2f5; /* Light grey for body gradient start */
            --light-bg-end: #ffffff; /* White for body gradient end */
            --card-bg-opacity: 0.85; /* Opacity for glass card background */
            --card-border-color: rgba(220, 220, 220, 0.7); /* Light border for glass card */
            --card-shadow-base: 0 15px 50px 0 rgba(0, 0, 0, 0.1);
            --card-shadow-hover: 0 20px 60px 0 rgba(0, 0, 0, 0.15);
            --text-dark: #333; /* Main text color */
            --text-muted: #6c757d; /* Muted text color */
            --form-border-color: #ced4da; /* Standard form control border */
            --form-focus-shadow: 0 0 0 0.25rem rgba(0, 123, 255, 0.25);
            --transition-speed: 0.3s;
        }

        body {
            font-family: 'Poppins', sans-serif; /* Consistent font */
            background: linear-gradient(135deg, var(--light-bg-start) 0%, var(--light-bg-end) 100%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            color: var(--text-dark); /* Default dark text for the page */
            transition: background-color var(--transition-speed), color var(--transition-speed);
        }

        /* General Glass Card Style (Copied from admin.jsp) */
        .glass-card {
            background: rgba(255, 255, 255, var(--card-bg-opacity));
            border-radius: 20px;
            padding: 2.5rem;
            box-shadow: var(--card-shadow-base);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
            border: 1px solid var(--card-border-color);
            color: var(--text-dark);
            transition: all var(--transition-speed) ease;
            margin-top: 30px; /* Ensure some top margin */
        }
        .glass-card:hover {
            transform: translateY(-3px); /* Subtle lift on hover */
            box-shadow: var(--card-shadow-hover); /* More pronounced shadow on hover */
        }

        /* Section Title Style (Copied from admin.jsp) */
        .section-title {
            font-weight: 600;
            color: var(--text-dark); /* Changed to text-dark for consistency with admin.jsp headers */
            margin-bottom: 1.5rem;
            text-align: center;
            position: relative;
            padding-bottom: 0.75rem;
        }
        .section-title::after {
            content: '';
            position: absolute;
            left: 50%;
            transform: translateX(-50%);
            bottom: 0;
            width: 80px;
            height: 3px;
            background-color: var(--primary-blue);
            border-radius: 5px;
        }

        /* Form Controls (Copied from admin.jsp) */
        .form-control, .form-select {
            background-color: var(--light-bg-end); /* Solid white background for inputs */
            border: 1px solid var(--form-border-color); /* Standard light grey border */
            color: var(--text-dark); /* Dark text input */
            border-radius: 10px; /* Rounded corners */
            padding: 0.85rem 1.25rem;
            transition: all var(--transition-speed) ease;
        }
        .form-control::placeholder {
            color: var(--text-muted);
        }
        .form-control:focus, .form-select:focus {
            border-color: var(--primary-blue);
            box-shadow: var(--form-focus-shadow);
            background-color: var(--light-bg-end);
            color: var(--text-dark);
            outline: none;
        }

        /* Labels (Copied from admin.jsp) */
        .form-label {
            font-weight: 500;
            color: var(--text-dark); /* Dark label color */
        }

        /* Custom Button Styles (Copied from admin.jsp) */
        .btn-primary {
            background: linear-gradient(45deg, var(--primary-blue), var(--accent-blue));
            border: none;
            padding: 0.85rem 1.5rem;
            border-radius: 10px;
            font-weight: 600;
            transition: all var(--transition-speed) ease;
            box-shadow: 0 6px 15px rgba(0, 123, 255, 0.3); /* Blue shadow */
            color: white; /* White text on blue button */
        }
        .btn-primary:hover {
            background: linear-gradient(45deg, var(--accent-blue), var(--primary-blue)); /* Inverted blue gradient on hover */
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0, 123, 255, 0.5);
        }

        /* Alert Styles (Copied from admin.jsp) */
        .alert {
            border-radius: 12px;
            font-weight: 500;
            text-shadow: none;
            background-color: var(--light-bg-end); /* Alerts are solid white */
            border: 1px solid rgba(0,0,0,0.1);
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            margin-top: 1.5rem; /* Add some spacing */
        }
        .alert-success {
            color: #155724; background-color: #d4edda; border-color: #c3e6cb;
        }
        .alert-danger {
            color: #721c24; background-color: #f8d7da; border-color: #f5c6cb;
        }
        /* Ensure navbar doesn't interfere with fixed layout */
        .navbar {
            position: sticky;
            top: 0;
            z-index: 1000;
        }

        /* Clock (Consistent with Faculty Dashboard) */
        #clock {
            position: fixed;
            top: 10px;
            right: 20px;
            font-size: 0.95rem;
            color: var(--text-muted);
            background-color: rgba(255, 255, 255, 0.8);
            padding: 5px 10px;
            border-radius: 8px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
            z-index: 1000;
        }

        /* REMOVED: Loading spinner CSS to ensure no spinner appears */
    </style>

    <script>
        // DO NOT CHANGE: Clock update function.
        function updateClock() {
            const now = new Date();
            const dateStr = now.toLocaleDateString(undefined, { weekday: 'long', year: 'numeric', month: 'short', day: 'numeric' });
            const timeStr = now.toLocaleTimeString();
            document.getElementById('clock').innerText = `${dateStr} | ${timeStr}`;
        }
        setInterval(updateClock, 1000); // Update every second


        // DO NOT CHANGE: AJAX helper function - Keeping XMLHttpRequest as is.
        function ajaxGet(url, callback, errorCallback) {
            var xhr = new XMLHttpRequest();
            xhr.open("GET", url, true);
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        callback(xhr.responseText);
                    } else {
                        if (errorCallback) errorCallback(xhr.status, xhr.statusText);
                    }
                }
            };
            xhr.send();
        }

        // MODIFIED: Helper to clear and show loading in dropdowns - Spinner removal
        function clearDropdown(id, loadingText = '-- Loading... --') {
            const dropdown = document.getElementById(id);
            dropdown.innerHTML = `<option value="">${loadingText}</option>`;
            dropdown.disabled = true; // Disable while loading
            // REMOVED: Spinner creation and display logic
        }

        // MODIFIED: Function to enable dropdowns - Spinner removal
        function enableDropdown(id, defaultText = '-- Select --') {
            const dropdown = document.getElementById(id);
            dropdown.disabled = false;
            // REMOVED: Spinner removal logic
            // If the dropdown is empty except for a potential loading option, add default.
            if (dropdown.options.length === 1 && dropdown.options[0].value === "") {
                dropdown.options[0].text = defaultText; // Update text of loading option
            } else if (dropdown.options.length === 0) { // If truly empty
                 dropdown.innerHTML = `<option value="">${defaultText}</option>`;
            }
        }

        // DO NOT CHANGE: Functions to load dynamic data based on selections (logic remains same).
        function loadDepartments() {
            clearDropdown('dept', '-- Loading Departments --');
            ajaxGet('DynamicDataServlet?action=getDepartments', function (response) {
                document.getElementById('dept').innerHTML = response;
                enableDropdown('dept', '-- Select Department --');
                clearDropdown('batch', '-- Select Department First --');
                clearDropdown('year', '-- Select Batch First --');
                clearDropdown('semester', '-- Select Year First --');
                clearDropdown('subject', '-- Select Semester First --');
                clearDropdown('faculty', '-- Select Subject First --');
            }, function(status, statusText) {
                document.getElementById('dept').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('dept', '-- Error --');
                console.error("Error loading departments:", status, statusText);
            });
        }

        function onDeptChange() {
            var deptId = document.getElementById('dept').value;
            clearDropdown('batch', '-- Loading Batches --');
            clearDropdown('year', '-- Select Batch First --');
            clearDropdown('semester', '-- Select Year First --');
            clearDropdown('subject', '-- Select Semester First --');
            clearDropdown('faculty', '-- Select Subject First --');

            if (deptId === '') {
                enableDropdown('batch', '-- Select Batch --');
                return;
            }
            ajaxGet('DynamicDataServlet?action=getBatches&deptId=' + deptId, function (response) {
                document.getElementById('batch').innerHTML = response;
                enableDropdown('batch', '-- Select Batch --');
            }, function(status, statusText) {
                document.getElementById('batch').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('batch', '-- Error --');
                console.error("Error loading batches:", status, statusText);
            });
        }

        function onBatchChange() {
            var deptId = document.getElementById('dept').value;
            var batch = document.getElementById('batch').value;
            clearDropdown('year', '-- Loading Years --');
            clearDropdown('semester', '-- Select Year First --');
            clearDropdown('subject', '-- Select Semester First --');
            clearDropdown('faculty', '-- Select Subject First --');

            if (batch === '') {
                enableDropdown('year', '-- Select Year --');
                return;
            }
            ajaxGet('DynamicDataServlet?action=getYears&deptId=' + deptId + '&batch=' + encodeURIComponent(batch), function (response) {
                document.getElementById('year').innerHTML = response;
                enableDropdown('year', '-- Select Year --');
            }, function(status, statusText) {
                document.getElementById('year').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('year', '-- Error --');
                console.error("Error loading years:", status, statusText);
            });
        }

        function onYearChange() {
            var deptId = document.getElementById('dept').value;
            var batch = document.getElementById('batch').value;
            var year = document.getElementById('year').value;
            clearDropdown('semester', '-- Loading Semesters --');
            clearDropdown('subject', '-- Select Semester First --');
            clearDropdown('faculty', '-- Select Subject First --');

            if (year === '') {
                enableDropdown('semester', '-- Select Semester --');
                return;
            }
            ajaxGet('DynamicDataServlet?action=getSemesters&deptId=' + deptId + '&batch=' + encodeURIComponent(batch) + '&year=' + year, function (response) {
                document.getElementById('semester').innerHTML = response;
                enableDropdown('semester', '-- Select Semester --');
            }, function(status, statusText) {
                document.getElementById('semester').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('semester', '-- Error --');
                console.error("Error loading semesters:", status, statusText);
            });
        }

        function onSemesterChange() {
            var deptId = document.getElementById('dept').value;
            var batch = document.getElementById('batch').value;
            var year = document.getElementById('year').value;
            var semester = document.getElementById('semester').value;
            clearDropdown('subject', '-- Loading Subjects --');
            clearDropdown('faculty', '-- Select Subject First --');

            if (semester === '') {
                enableDropdown('subject', '-- Select Subject --');
                return;
            }
            ajaxGet('DynamicDataServlet?action=getSubjects&deptId=' + deptId + '&batch=' + encodeURIComponent(batch) + '&year=' + year + '&semester=' + semester, function (response) {
                document.getElementById('subject').innerHTML = response;
                enableDropdown('subject', '-- Select Subject --');
            }, function(status, statusText) {
                document.getElementById('subject').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('subject', '-- Error --');
                console.error("Error loading subjects:", status, statusText);
            });
        }

        function onSubjectChange() {
            var deptId = document.getElementById('dept').value;
            var batch = document.getElementById('batch').value;
            var year = document.getElementById('year').value;
            var semester = document.getElementById('semester').value;
            var subjectId = document.getElementById('subject').value;
            clearDropdown('faculty', '-- Loading Faculty --');

            if (subjectId === '') {
                enableDropdown('faculty', '-- Select Faculty --');
                return;
            }
            ajaxGet('DynamicDataServlet?action=getFaculty&deptId=' + deptId + '&batch=' + encodeURIComponent(batch) + '&year=' + year + '&semester=' + semester + '&subjectId=' + subjectId, function (response) {
                document.getElementById('faculty').innerHTML = response;
                enableDropdown('faculty', '-- Select Faculty --');
            }, function(status, statusText) {
                document.getElementById('faculty').innerHTML = "<option value=''>-- Error Loading --</option>";
                enableDropdown('faculty', '-- Error --');
                console.error("Error loading faculty:", status, statusText);
            });
        }

        // DO NOT CHANGE: window.onload and theme application - only ensured clock update is called.
        window.onload = function () {
            loadDepartments();
            updateClock(); // Initial clock update on page load

            // Initialize Flatpickr for time inputs
            flatpickr("#startTime", {
                enableTime: true,
                noCalendar: true,
                dateFormat: "H:i:S", // Ensures HH:MM:SS format for backend consistency
                time_24hr: true,     // Use 24-hour format
                minuteIncrement: 1,  // Allows selection of every minute (e.g., 4:45, 4:50)
                // If you want to limit the range, you can add minTime and maxTime
                // minTime: "08:00",
                // maxTime: "17:00"
            });

            flatpickr("#endTime", {
                enableTime: true,
                noCalendar: true,
                dateFormat: "H:i:S", // Ensures HH:MM:SS format for backend consistency
                time_24hr: true,     // Use 24-hour format
                minuteIncrement: 1,  // Allows selection of every minute (e.g., 4:45, 4:50)
                // minTime: "08:00",
                // maxTime: "17:00"
            });

            // Apply theme on page load (consistent with other pages)
            const savedTheme = localStorage.getItem('theme') || 'light';
            document.documentElement.setAttribute('data-bs-theme', savedTheme);
            // We control the body background with our custom gradient,
            // but we can still toggle text-dark/light classes for consistency.
            document.body.className = savedTheme === 'dark' ? 'text-light' : 'text-dark';

            // Keeping this function as it was in your provided code,
            // even if its specific CSS manipulations might be less necessary
            // now that core styles are in CSS variables and classes.
            applyThemeSpecificStyles(savedTheme);
        };

        // DO NOT CHANGE: Function to apply theme-specific styles (retained as provided).
        function applyThemeSpecificStyles(theme) {
            if (theme === 'dark') {
                document.querySelectorAll('.glass-card, .form-control, .form-select').forEach(function(el) {
                    el.style.backgroundColor = '#1e293b'; /* surface-dark */
                    el.style.color = '#f1f5f9'; /* text-dark */
                    el.style.borderColor = '#334155'; /* border color for dark */
                });
                document.querySelectorAll('h2, .form-label').forEach(function(el) {
                    el.style.color = '#f1f5f9'; // Adjust heading and label color for dark mode
                });
            } else {
                // Reset styles for light mode
                document.querySelectorAll('.glass-card, .form-control, .form-select').forEach(function(el) {
                    el.style.backgroundColor = '';
                    el.style.color = '';
                    el.style.borderColor = '';
                });
                document.querySelectorAll('h2, .form-label').forEach(function(el) {
                    el.style.color = '';
                });
            }
        }
    </script>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div id="clock"></div>

    <div class="container py-5">
        <div class="glass-card mx-auto" style="max-width: 900px;">
            <h2 class="section-title">
                <i class="fas fa-calendar-plus me-2"></i> Add Timetable Entry
            </h2>

            <%-- Display messages from previous requests --%>
            <% if (status != null) { %>
                <div class="alert alert-<%= "success".equals(status) ? "success" : "danger" %> alert-dismissible fade show text-center" role="alert">
                    <%= (msg != null) ? msg : ("success".equals(status) ? "Operation successful." : "An error occurred.") %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } else if (errorMessage != null) { %>
                <div class="alert alert-danger alert-dismissible fade show text-center" role="alert">
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <form action="AddTimetableServlet" method="post" class="row g-3">
                <div class="col-md-6">
                    <label for="dept" class="form-label">Department:</label>
                    <select id="dept" name="deptId" onchange="onDeptChange()" class="form-select" required>
                        <option value="">Loading...</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="batch" class="form-label">Batch:</label>
                    <select id="batch" name="batch" onchange="onBatchChange()" class="form-select" required>
                        <option value="">-- Select Batch --</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="year" class="form-label">Year:</label>
                    <select id="year" name="year" onchange="onYearChange()" class="form-select" required>
                        <option value="">-- Select Year --</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="semester" class="form-label">Semester:</label>
                    <select id="semester" name="semester" onchange="onSemesterChange()" class="form-select" required>
                        <option value="">-- Select Semester --</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="subject" class="form-label">Subject:</label>
                    <select id="subject" name="subjectId" onchange="onSubjectChange()" class="form-select" required>
                        <option value="">-- Select Subject --</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="faculty" class="form-label">Faculty:</label>
                    <select id="faculty" name="facultyId" class="form-select" required>
                        <option value="">-- Select Faculty --</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="day" class="form-label">Day:</label>
                    <select id="day" name="day" class="form-select" required>
                        <option value="">-- Select Day --</option>
                        <option value="Monday">Monday</option>
                        <option value="Tuesday">Tuesday</option>
                        <option value="Wednesday">Wednesday</option>
                        <option value="Thursday">Thursday</option>
                        <option value="Friday">Friday</option>
                        <option value="Saturday">Saturday</option>
                        <option value="Sunday">Sunday</option>
                    </select>
                </div>

                <div class="col-md-6">
                    <label for="roomNo" class="form-label">Room No:</label>
                    <input type="text" id="roomNo" name="roomNo" class="form-control" placeholder="e.g., A101" required>
                </div>

                <div class="col-md-6">
                    <label for="startTime" class="form-label">Start Time:</label>
                    <input type="text" id="startTime" name="startTime" class="form-control" placeholder="Select Start Time" required>
                </div>

                <div class="col-md-6">
                    <label for="endTime" class="form-label">End Time:</label>
                    <input type="text" id="endTime" name="endTime" class="form-control" placeholder="Select End Time" required>
                </div>

                <div class="col-12 text-center mt-4">
                    <button type="submit" class="btn btn-primary px-5">
                        <i class="fas fa-plus-circle me-2"></i> Add Timetable Entry
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <%-- jQuery is not explicitly used by the current scripts, but kept if you have other dependencies --%>
    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>