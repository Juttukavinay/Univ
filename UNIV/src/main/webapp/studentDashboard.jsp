<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Student, model.Timetable, model.Attendance" %>
<%@ page session="true" %>

<%
    Student student = (Student) session.getAttribute("student");
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    // If session is invalid and not a logout success, redirect to login
    if (student == null && !"logout".equals(success)) {
        response.sendRedirect("login.jsp?error=session");
        return;
    }

    List<Timetable> timetable = (List<Timetable>) request.getAttribute("timetable");
    List<Attendance> attendanceList = (List<Attendance>) request.getAttribute("attendanceList");

    List<String> days = Arrays.asList("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday");

    Set<String> timeSlotsSet = new TreeSet<>((a, b) -> {
        String startA = a.split("-")[0];
        String startB = b.split("-")[0];
        return startA.compareTo(startB);
    });

    if (timetable != null) {
        for (Timetable t : timetable) {
            timeSlotsSet.add(t.getStartTime().toString().substring(0, 5) + "-" + t.getEndTime().toString().substring(0, 5));
        }
    }

    List<String> timeSlots = new ArrayList<>(timeSlotsSet);

    Map<String, Map<String, Timetable>> timetableGrid = new LinkedHashMap<>();
    for (String day : days) {
        Map<String, Timetable> row = new LinkedHashMap<>();
        for (String slot : timeSlots) {
            row.put(slot, null);
        }
        timetableGrid.put(day, row);
    }

    if (timetable != null) {
        for (Timetable t : timetable) {
            String slot = t.getStartTime().toString().substring(0, 5) + "-" + t.getEndTime().toString().substring(0, 5);
            Map<String, Timetable> row = timetableGrid.get(t.getDay());
            if (row != null) {
                row.put(slot, t);
            }
        }
    }

    Map<String, List<Attendance>> attendanceBySubject = new TreeMap<>();
    Map<String, List<Attendance>> attendanceByDate = new TreeMap<>();
    int totalClasses = 0, presentClasses = 0, absentClasses = 0;

    if (attendanceList != null) {
        for (Attendance a : attendanceList) {
            totalClasses++;
            if ("Present".equalsIgnoreCase(a.getStatus())) presentClasses++;
            else absentClasses++;

            attendanceBySubject.computeIfAbsent(a.getSubjectName(), k -> new ArrayList<>()).add(a);
            attendanceByDate.computeIfAbsent(a.getDate().toString(), k -> new ArrayList<>()).add(a);
        }
    }

    double overallPercentage = (totalClasses > 0) ? ((double) presentClasses / totalClasses) * 100 : 0.0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        :root {
            --primary: #34495e;
            --secondary: #f5f6fa;
            --success: #2ecc71;
            --danger: #e74c3c;
            --warning: #f39c12;
            --info: #1abc9c;
            --dark: #2c3e50;
            --text-dark: #34495e;
            --text-muted: #7f8c8d;
            --hover-blue: #3498db;
            --shadow: 0 6px 25px rgba(0, 0, 0, 0.15);
            --gradient-primary: linear-gradient(135deg, #34495e, #2c3e50);
            --gradient-success: linear-gradient(135deg, #2ecc71, #27ae60);
            --gradient-danger: linear-gradient(135deg, #e74c3c, #c0392b);
            --transition: all 0.3s ease;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: #ffffff;
            color: var(--text-dark);
            padding-top: 140px;
            overflow-x: hidden;
        }

        /* Top Navbar */
        .top-navbar {
            background: var(--gradient-primary) !important;
            box-shadow: var(--shadow);
            position: fixed;
            top: 0;
            width: 100%;
            z-index: 1020;
            padding: 0.5rem 0;
        }

        .top-navbar .navbar-brand {
            display: flex;
            align-items: center;
            color: #fff !important;
            font-size: 1.1rem;
            font-weight: 600;
        }

        .top-navbar .navbar-brand img {
            height: 45px;
            margin-right: 12px;
            border-radius: 5px;
        }

        .top-navbar .university-info .main-title {
            font-size: 1.2rem;
            font-weight: 700;
        }

        .top-navbar .university-info .address {
            font-size: 0.85rem;
            opacity: 0.9;
        }

        .top-navbar .nav-link {
            color: #fff !important;
            font-size: 0.95rem;
            padding: 0.5rem 1rem;
            transition: var(--transition);
        }

        .top-navbar .nav-link:hover {
            color: var(--hover-blue) !important;
            background-color: rgba(255, 255, 255, 0.1);
            border-radius: 5px;
        }

        .top-navbar .form-control {
            background-color: rgba(255, 255, 255, 0.2);
            border: none;
            border-radius: 25px;
            padding-left: 2.5rem;
            color: #fff;
            font-size: 0.9rem;
        }

        .top-navbar .form-control::placeholder {
            color: rgba(255, 255, 255, 0.7);
        }

        .top-navbar .search-container .fas.fa-search {
            color: rgba(255, 255, 255, 0.7);
            left: 15px;
        }

        /* Profile Dropdown */
        .top-navbar .dropdown-toggle::after {
            border-color: #fff;
        }

        .top-navbar .dropdown-menu {
            background: var(--gradient-primary);
            border: none;
            border-radius: 10px;
            box-shadow: var(--shadow);
            margin-top: 0.5rem;
        }

        .top-navbar .dropdown-item {
            color: #fff;
            font-size: 0.95rem;
            padding: 0.5rem 1.5rem;
            transition: var(--transition);
        }

        .top-navbar .dropdown-item:hover {
            background-color: rgba(255, 255, 255, 0.1);
            color: var(--hover-blue);
        }

        /* Hover effect for dropdown */
        .top-navbar .dropdown:hover .dropdown-menu {
            display: block;
        }

        /* Student Dashboard Navbar */
        .student-dashboard-navbar {
            background: #ffffff !important;
            box-shadow: var(--shadow);
            position: fixed;
            top: 70px;
            width: 100%;
            z-index: 1010;
        }

        .student-dashboard-navbar .navbar-brand {
            font-weight: 700;
            font-size: 1.6rem;
            color: var(--text-dark) !important;
        }

        .student-dashboard-navbar .nav-link {
            color: var(--text-dark) !important;
            font-weight: 500;
            padding: 0.75rem 1.25rem;
            position: relative;
            transition: var(--transition);
        }

        .student-dashboard-navbar .nav-link:hover,
        .student-dashboard-navbar .nav-link.active {
            color: var(--hover-blue) !important;
        }

        .student-dashboard-navbar .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            width: 0;
            height: 3px;
            background: var(--hover-blue);
            transition: var(--transition);
            transform: translateX(-50%);
        }

        .student-dashboard-navbar .nav-link:hover::after,
        .student-dashboard-navbar .nav-link.active::after {
            width: 80%;
        }

        /* Responsive Adjustments */
        @media (max-width: 991px) {
            body {
                padding-top: 200px;
            }

            .top-navbar {
                min-height: 70px;
            }

            .top-navbar .navbar-collapse {
                background: var(--gradient-primary);
                padding: 1rem;
                margin-top: 0.5rem;
                border-radius: 10px;
            }

            .student-dashboard-navbar {
                top: 120px;
            }

            .student-dashboard-navbar .navbar-collapse {
                background: #ffffff;
                padding: 1rem;
                margin-top: 0.5rem;
                border-radius: 10px;
                box-shadow: var(--shadow);
            }

            .navbar-toggler {
                z-index: 1021;
            }

            .navbar-collapse {
                z-index: 1019;
            }

            /* Disable hover on mobile */
            .top-navbar .dropdown:hover .dropdown-menu {
                display: none;
            }
        }

        /* Hero Section */
        .hero-section {
            background: var(--gradient-primary);
            color: #fff;
            padding: 5rem 0;
            text-align: center;
            position: relative;
            overflow: hidden;
            border-bottom-left-radius: 30px;
            border-bottom-right-radius: 30px;
        }

        .hero-section::before {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 50px;
            background: url("data:image/svg+xml,%3Csvg viewBox='0 0 1200 120' preserveAspectRatio='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M1200 120L0 16.48V0H1200V120z' fill='%23fff'/%3E%3C/svg%3E") no-repeat bottom;
            background-size: cover;
        }

        .hero-section h1 {
            font-weight: 700;
            font-size: 2.5rem;
            margin-bottom: 1rem;
            text-shadow: 0 2px 5px rgba(0, 0, 0, 0.2);
        }

        .hero-section .profile-info {
            background: #ffffff;
            border-radius: 15px;
            padding: 1.5rem;
            margin-top: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid rgba(0, 0, 0, 0.05);
            color: var(--text-dark);
            animation: fadeInUp 1s ease;
        }

        /* Content Sections */
        .content-section {
            background: #ffffff;
            padding: 3rem;
            border-radius: 15px;
            box-shadow: var(--shadow);
            margin-bottom: 3rem;
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .section-title {
            font-weight: 600;
            font-size: 1.8rem;
            color: var(--text-dark);
            margin-bottom: 2rem;
            position: relative;
        }

        .section-title::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 0;
            width: 50px;
            height: 4px;
            background: var(--gradient-primary);
        }

        /* Tables */
        .table {
            border-radius: 10px;
            overflow: hidden;
            box-shadow: var(--shadow);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .table thead th {
            background: var(--gradient-primary);
            color: #fff;
            font-weight: 600;
        }

        .table tbody tr {
            transition: var(--transition);
        }

        .table tbody tr:hover {
            background: var(--secondary);
            transform: translateY(-2px);
            color: var(--hover-blue);
        }

        .timetable-cell {
            min-width: 150px;
            white-space: normal;
        }

        /* Cards */
        .card-summary {
            border: 1px solid rgba(0, 0, 0, 0.05);
            border-radius: 15px;
            overflow: hidden;
            box-shadow: var(--shadow);
            transition: var(--transition);
            background: #ffffff;
        }

        .card-summary:hover {
            transform: scale(1.05);
            border-color: var(--hover-blue);
        }

        .card-summary .card-body {
            background: var(--gradient-primary);
            color: #fff;
        }

        .bg-summary-total .card-body { background: var(--gradient-primary); }
        .bg-summary-present .card-body { background: var(--gradient-success); }
        .bg-summary-absent .card-body { background: var(--gradient-danger); }

        /* Alerts */
        .alert {
            border-radius: 10px;
            box-shadow: var(--shadow);
            font-weight: 500;
        }

        /* Buttons */
        .btn-success {
            background: var(--gradient-success);
            border: none;
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 500;
            box-shadow: 0 2px 10px rgba(46, 204, 113, 0.3);
            transition: var(--transition);
        }

        .btn-success:hover {
            background: var(--hover-blue);
            transform: scale(1.1);
            box-shadow: 0 4px 15px rgba(52, 152, 219, 0.5);
        }

        .btn-danger {
            background: var(--gradient-danger);
            border: none;
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 500;
            box-shadow: 0 2px 10px rgba(231, 76, 60, 0.3);
            transition: var(--transition);
        }

        .btn-danger:hover {
            background: var(--hover-blue);
            transform: scale(1.1);
            box-shadow: 0 4px 15px rgba(52, 152, 219, 0.5);
        }

        /* Modal */
        .modal-content {
            border: none;
            border-radius: 20px;
            overflow: hidden;
            background: linear-gradient(135deg, #2c3e50, #34495e);
            box-shadow: var(--shadow);
            animation: animate__zoomIn 0.5s ease;
        }

        .modal-header {
            background: var(--gradient-primary);
            border: none;
            padding: 1.5rem;
        }

        .modal-title {
            color: #fff;
            font-weight: 600;
            font-size: 1.5rem;
        }

        .modal-body {
            background: rgba(44, 62, 80, 0.95);
            color: #fff;
            padding: 2rem;
            font-size: 1.1rem;
        }

        .modal-body i {
            font-size: 2rem;
            margin-bottom: 1rem;
            color: var(--warning);
        }

        .modal-body .form-label {
            color: #fff;
            font-weight: 500;
        }

        .modal-body .form-control {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.3);
            color: #fff;
            border-radius: 10px;
        }

        .modal-body .form-control:focus {
            background: rgba(255, 255, 255, 0.2);
            border-color: var(--hover-blue);
            box-shadow: 0 0 5px rgba(52, 152, 219, 0.5);
        }

        .modal-footer {
            border: none;
            background: rgba(44, 62, 80, 0.95);
            padding: 1.5rem;
            justify-content: center;
        }

        /* Success Overlay */
        .success-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(10px);
            z-index: 2000;
            justify-content: center;
            align-items: center;
            animation: animate__fadeIn 0.5s ease;
        }

        .success-container {
            background: #ffffff;
            padding: 3rem;
            border-radius: 20px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(0, 0, 0, 0.05);
            max-width: 500px;
            width: 90%;
            text-align: center;
            animation: animate__zoomIn 0.5s ease;
        }

        .success-container .bi-check-circle-fill {
            color: var(--success);
            font-size: 5rem;
            margin-bottom: 1.5rem;
            animation: animate__rotateIn 1s ease;
            display: block;
            line-height: normal;
        }

        .success-container h2 {
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 1rem;
        }

        .success-container p {
            color: var(--text-muted);
            font-size: 1.2rem;
        }

        /* Loading Overlay */
        .loading-overlay {
            background: #ffffff;
            border-radius: 15px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        /* Charts */
        .chart-container {
            height: 300px;
            padding: 1.5rem;
            background: #ffffff;
            border-radius: 15px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>

<div id="success-overlay" class="success-overlay">
    <div class="success-container">
        <i class="bi bi-check-circle-fill"></i>
        <h2>Logout Successful!</h2>
        <p>You have been logged out. Redirecting to login page in <span id="countdown">3</span> seconds...</p>
    </div>
</div>

<% if (!"logout".equals(success)) { %>
<nav class="navbar navbar-expand-lg top-navbar">
    <div class="container-fluid">
        <a class="navbar-brand" href="studentDashboard">
            <img src="/UNIV/assets/JNTULOGO.jpg" alt="JNTU Logo">
            <div class="university-info">
                <span class="main-title">JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY GURAZADA</span>
                <span class="address">VIZIANAGARAM-535 003, A.P</span>
            </div>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#topNavbarNav" aria-controls="topNavbarNav" aria-expanded="false" aria-label="Toggle top navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse justify-content-end" id="topNavbarNav">
            <ul class="navbar-nav quick-links">
                <li class="nav-item"><a class="nav-link" href="#">Anti-Ragging</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Ideaclub</a></li>
                <li class="nav-item"><a class="nav-link" href="#">GreenCampus</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Molis</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Events</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Yogandhra</a></li>
              
            </ul>
            <form class="d-flex ms-lg-3 mt-2 mt-lg-0" role="search">
                <div class="search-container">
                    <i class="fas fa-search"></i>
                    <input class="form-control me-2" type="search" placeholder="Search..." aria-label="Search">
                </div>
            </form>
        </div>
    </div>
</nav>

<nav class="navbar navbar-expand-lg student-dashboard-navbar bg-light sticky-top shadow-sm">
    <div class="container-fluid">
        <a class="navbar-brand" href="#top">
            <i class="fas fa-graduation-cap me-2"></i>Dashboard
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarContent"
            aria-controls="navbarContent" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navbarContent">
            <!-- Left Side Navigation -->
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item">
                    <a class="nav-link active" href="#top">
                        <i class="fas fa-home me-1"></i> Home
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#timetable-section">
                        <i class="fas fa-calendar-alt me-1"></i> Timetable
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#attendance-records-section">
                        <i class="fas fa-clipboard-list me-1"></i> Attendance Records
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#attendance-stats-section">
                        <i class="fas fa-chart-pie me-1"></i> Attendance Statistics
                    </a>
                </li>

                <!-- Profile Dropdown -->
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="profileDropdown" role="button"
                        data-bs-toggle="dropdown" aria-expanded="false">
                        <i class="fas fa-user-circle me-1"></i> Profile
                    </a>
                    <ul class="dropdown-menu" aria-labelledby="profileDropdown">
                        <li>
                            <a class="dropdown-item" href="#profile-section">
                                <i class="fas fa-user me-2"></i> View Profile
                            </a>
                        </li>
                        <li>
                            <a class="dropdown-item" href="#" data-bs-toggle="modal" data-bs-target="#profileModal">
                                <i class="fas fa-edit me-2"></i> Edit Profile
                            </a>
                        </li>
                    </ul>
                </li>
            </ul>

            <!-- Right Side Logout -->
            <ul class="navbar-nav ms-auto mb-2 mb-lg-0">
                <li class="nav-item">
                    <a class="nav-link text-danger" href="#" data-bs-toggle="modal" data-bs-target="#logoutModal">
                        <i class="fas fa-sign-out-alt me-2"></i> Logout
                    </a>
                </li>
            </ul>
        </div>
    </div>
</nav>


<div class="hero-section" id="top">
    <div class="container">
        <h1>Welcome, <%= student.getStudentName() %>!</h1>
        <p>Your academic journey at <%= (student.getDeptName() != null) ? student.getDeptName() : "Your Institution" %>.</p>
        <div class="profile-info">
            <i class="fas fa-graduation-cap me-2"></i> Roll No: <%= student.getRollNo() %><br>
            <i class="fas fa-envelope me-2"></i> Email: <%= student.getEmail() %>
        </div>
    </div>
</div>

<div class="container mt-5" id="dashboard-content">
    <% if ("1".equals(success)) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle me-2"></i> Profile updated successfully!
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <% } else if ("1".equals(error)) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-times-circle me-2"></i> Failed to update profile. Please try again.
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <% } %>
 <div id="profile-section" class="content-section">
        <h4 class="section-title"><i class="fas fa-user me-2"></i> Your Profile</h4>
        <div class="card">
            <div class="card-body">
                <p><strong>Name:</strong> <%= student.getStudentName() %></p>
                <p><strong>Roll No:</strong> <%= student.getRollNo() %></p>
                <p><strong>Email:</strong> <%= student.getEmail() %></p>
                <p><strong>Department:</strong> <%= (student.getDeptName() != null) ? student.getDeptName() : "N/A" %></p>
            </div>
        </div>
    </div>
    <div id="timetable-section" class="content-section">
        <h4 class="section-title"><i class="fas fa-calendar-alt me-2"></i> Your Timetable</h4>
        <div id="timetable-loading" class="loading-overlay">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">Loading Timetable...</span>
            </div>
            <p class="mt-2">Fetching your schedule...</p>
        </div>
        <div id="timetable-content" class="d-none">
            <% if (timetable == null || timetable.isEmpty()) { %>
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i> No timetable found for your batch.
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-bordered text-center">
                        <thead>
                            <tr>
                                <th>Day / Time</th>
                                <% for (String slot : timeSlots) { %>
                                    <th><%= slot %></th>
                                <% } %>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (String day : days) {
                            Map<String, Timetable> row = timetableGrid.get(day);
                        %>
                            <tr>
                                <th class="text-start"><%= day %></th>
                                <% for (String slot : timeSlots) {
                                    Timetable t = row.get(slot);
                                %>
                                <td class="timetable-cell">
                                    <% if (t != null) { %>
                                        <strong><%= t.getCourseTitle() %></strong><br>
                                        <small class="text-muted"><i class="fas fa-chalkboard-teacher me-1"></i><%= t.getFacultyName() != null ? t.getFacultyName() : "N/A" %></small><br>
                                        <small class="text-muted"><i class="fas fa-building me-1"></i><%= t.getRoomNo() != null ? t.getRoomNo() : "N/A" %></small>
                                    <% } else { %>
                                        -
                                    <% } %>
                                </td>
                                <% } %>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>
</div>
    <div id="attendance-records-section" class="content-section">
        <h4 class="section-title"><i class="fas fa-clipboard-list me-2"></i> Your Attendance Records</h4>
        <div id="attendance-records-loading" class="loading-overlay">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">Loading Attendance...</span>
            </div>
            <p class="mt-2">Retrieving your records...</p>
        </div>
        <div id="attendance-records-content" class="d-none">
            <% if (attendanceList == null || attendanceList.isEmpty()) { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i> No attendance records found yet.
                </div>
            <% } else {
                String lastDate = "";
            %>
                <div class="table-responsive">
                    <table class="table table-bordered">
                        <thead>
                            <tr>
                                <th>Date</th>
                                <th>Subject</th>
                                <th>Faculty</th>
                                <th>Time Slot</th>
                                <th>Status</th>
                                <th>Marked At</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (Attendance att : attendanceList) {
                            String currentDate = att.getDate().toString();
                        %>
                            <tr>
                                <td>
                                    <% if (!currentDate.equals(lastDate)) { %>
                                        <strong><%= currentDate %></strong>
                                        <% lastDate = currentDate; %>
                                    <% } %>
                                </td>
                                <td><%= att.getSubjectName() %></td>
                                <td><%= att.getFacultyName() %></td>
                                <td><%= att.getStartTime().toString().substring(0, 5) %> - <%= att.getEndTime().toString().substring(0, 5) %></td>
                                <td class="<%= "Present".equals(att.getStatus()) ? "text-success" : "text-danger" %>">
                                    <strong><i class="fas <%= "Present".equals(att.getStatus()) ? "fa-check-circle" : "fa-times-circle" %> me-1"></i><%= att.getStatus() %></strong>
                                </td>
                                <td><%= att.getMarkedAt() != null ? att.getMarkedAt().toString().substring(0, 19) : "-" %></td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

    <div id="attendance-stats-section" class="content-section">
        <h4 class="section-title"><i class="fas fa-chart-pie me-2"></i> Your Attendance Statistics</h4>
        <% if (attendanceList == null || attendanceList.isEmpty()) { %>
            <div class="alert alert-info">
                <i class="fas fa-chart-line me-2"></i> No attendance data available.
            </div>
        <% } else { %>
            <div class="row g-4 mb-4">
                <div class="col-md-4">
                    <div class="card card-summary text-center bg-summary-total">
                        <div class="card-body">
                            <h5>Total Classes</h5>
                            <h2><%= totalClasses %></h2>
                            <p class="mb-0">Recorded so far</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card card-summary text-center bg-summary-present">
                        <div class="card-body">
                            <h5>Classes Present</h5>
                            <h2><%= presentClasses %></h2>
                            <p class="mb-0">Great job!</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card card-summary text-center bg-summary-absent">
                        <div class="card-body">
                            <h5>Classes Absent</h5>
                            <h2><%= absentClasses %></h2>
                            <p class="mb-0">Try to attend more</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row g-4 mb-4">
                <div class="col-md-6">
                    <div class="card bg-light h-100">
                        <div class="card-body">
                            <h5 class="card-title"><i class="fas fa-percentage me-2"></i>Overall Attendance</h5>
                            <p class="card-text fs-2 <%= overallPercentage >= 75 ? "text-success" : (overallPercentage >= 60 ? "text-warning" : "text-danger") %>">
                                <%= String.format("%.2f", overallPercentage) %>%
                            </p>
                            <p class="card-text text-muted">Aim for 75%+!</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="card bg-light h-100">
                        <div class="card-body">
                            <h5 class="card-title"><i class="fas fa-book me-2"></i>Total Subjects</h5>
                            <p class="card-text fs-2">
                                <%
                                    Set<String> uniqueSubjects = new HashSet<>();
                                    if (timetable != null) {
                                        for (Timetable t : timetable) {
                                            uniqueSubjects.add(t.getCourseTitle());
                                        }
                                    }
                                    out.print(uniqueSubjects.size());
                                %>
                            </p>
                            <p class="card-text text-muted">Current semester subjects.</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row mb-5">
                <div class="col-md-6 mb-4">
                    <div class="card h-100">
                        <div class="card-body">
                            <h5 class="card-title">Overall Attendance Distribution</h5>
                            <div class="chart-container">
                                <canvas id="overallAttendanceChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 mb-4">
                    <div class="card h-100">
                        <div class="card-body">
                            <h5 class="card-title">Attendance by Subject</h5>
                            <div class="chart-container">
                                <canvas id="subjectAttendanceChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card mb-4">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <span><i class="fas fa-book me-2"></i>Attendance by Subject</span>
                    <select id="subjectSelect" class="form-select w-auto" onchange="filterSubject(this.value)">
                        <option value="">All Subjects</option>
                        <%
                            List<String> sortedSubjects = new ArrayList<>(attendanceBySubject.keySet());
                            Collections.sort(sortedSubjects);
                            for (String subj : sortedSubjects) {
                        %>
                            <option value="<%= subj %>"><%= subj %></option>
                        <% } %>
                    </select>
                </div>
                <div class="card-body" id="subjectData">
                    <% for (String subj : sortedSubjects) {
                        List<Attendance> subjectAttendance = attendanceBySubject.get(subj);
                        int subjTotal = subjectAttendance.size();
                        long subjPresent = subjectAttendance.stream().filter(a -> "Present".equalsIgnoreCase(a.getStatus())).count();
                        double subjPercentage = (subjTotal > 0) ? ((double) subjPresent / subjTotal) * 100 : 0.0;
                    %>
                        <div class="subject-block" data-subject="<%= subj %>">
                            <h5><%= subj %>
                                <span class="badge bg-primary"><%= String.format("%.2f", subjPercentage) %>%</span>
                                <small class="<%= subjPercentage >= 75 ? "text-success" : (subjPercentage >= 60 ? "text-warning" : "text-danger") %>">
                                    (<%= subjPresent %>/<%= subjTotal %>)
                                </small>
                            </h5>
                            <div class="table-responsive">
                                <table class="table table-sm table-bordered">
                                    <thead>
                                        <tr>
                                            <th>Date</th>
                                            <th>Faculty</th>
                                            <th>Time Slot</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Attendance a : subjectAttendance) { %>
                                            <tr>
                                                <td><%= a.getDate().toString() %></td>
                                                <td><%= a.getFacultyName() %></td>
                                                <td><%= a.getStartTime().toString().substring(0,5) %> - <%= a.getEndTime().toString().substring(0,5) %></td>
                                                <td class="<%= "Present".equalsIgnoreCase(a.getStatus()) ? "text-success" : "text-danger" %>">
                                                    <i class="fas <%= "Present".equalsIgnoreCase(a.getStatus()) ? "fa-check-circle" : "fa-times-circle" %> me-1"></i><%= a.getStatus() %>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>

            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <span><i class="fas fa-calendar-day me-2"></i>Attendance by Date</span>
                    <select id="dateSelect" class="form-select w-auto" onchange="filterDate(this.value)">
                        <option value="">All Dates</option>
                        <% for (String date : attendanceByDate.keySet()) { %>
                            <option value="<%= date %>"><%= date %></option>
                        <% } %>
                    </select>
                </div>
                <div class="card-body" id="dateData">
                    <% for (Map.Entry<String, List<Attendance>> entry : attendanceByDate.entrySet()) { %>
                        <div class="date-block" data-date="<%= entry.getKey() %>">
                            <h6><%= entry.getKey() %></h6>
                            <div class="table-responsive">
                                <table class="table table-sm table-bordered">
                                    <thead>
                                        <tr>
                                            <th>Subject</th>
                                            <th>Faculty</th>
                                            <th>Time Slot</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Attendance a : entry.getValue()) { %>
                                            <tr>
                                                <td><%= a.getSubjectName() %></td>
                                                <td><%= a.getFacultyName() %></td>
                                                <td><%= a.getStartTime().toString().substring(0,5) %> - <%= a.getEndTime().toString().substring(0,5) %></td>
                                                <td class="<%= "Present".equalsIgnoreCase(a.getStatus()) ? "text-success" : "text-danger" %>">
                                                    <i class="fas <%= "Present".equalsIgnoreCase(a.getStatus()) ? "fa-check-circle" : "fa-times-circle" %> me-1"></i><%= a.getStatus() %>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } %>
    </div>

   
<% } %>

<div class="modal fade" id="logoutModal" tabindex="-1" aria-labelledby="logoutModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="logoutModalLabel"><i class="fas fa-sign-out-alt me-2"></i>Confirm Logout</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <i class="fas fa-exclamation-triangle"></i>
                <p>Are you sure you want to log out? You'll need to sign in again to access your dashboard.</p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-success" data-bs-dismiss="modal"><i class="fas fa-times me-2"></i>Cancel</button>
                <a href="LogoutServlet" class="btn btn-danger"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
            </div>
        </div>
    </div>
</div>

<!-- Profile Modal (Replaced from second JSP) -->
<div class="modal fade" id="profileModal" tabindex="-1" aria-labelledby="profileModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content shadow">
            <div class="modal-header bg-primary text-white">
         <h5 class="modal-title">👤 <%= student.getStudentName() %>'s Profile</h5>

           
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <!-- View Mode -->
                <div id="profileView">
                    <div class="text-center">
                        <img src="https://cdn-icons-png.flaticon.com/512/847/847969.png" class="rounded-circle mb-3" width="100" height="100" />
                        <h5><%= student.getStudentName() %></h5>
                    </div>
                    <p><strong>🎓 Roll No:</strong> <%= student.getRollNo() %></p>
                    <p><strong>📚 Department Name:</strong> <%= student.getDeptName() != null ? student.getDeptName() : "N/A" %> - <%= student.getBatch() != null ? student.getBatch() : "Batch N/A" %></p>
                    <p><strong>🆔 Department ID:</strong> <%= student.getDeptId() %></p>
                    <p><strong>📧 Email:</strong> <%= student.getEmail() %></p>
                    <p><strong>📅 Year:</strong> <%= student.getYear() %></p>
                    <p><strong>📘 Semester:</strong> <%= student.getSemester() %></p>
                    <div class="d-flex justify-content-end">
                        <button class="btn btn-outline-primary btn-sm" onclick="toggleEdit(true)">✏ Edit</button>
                    </div>
                </div>

                <!-- Edit Mode -->
                <form id="editProfileForm" class="d-none" method="post" action="updateStudentProfile">
                    <div class="mb-2">
                        <label>Full Name</label>
                        <input type="text" class="form-control" name="studentName" value="<%= student.getStudentName() %>" required>
                    </div>
                    <div class="mb-2">
                        <label>Email</label>
                        <input type="email" class="form-control" name="email" value="<%= student.getEmail() %>" required>
                    </div>
                    <div class="mb-2">
                        <label>Year</label>
                        <input type="number" class="form-control" name="year" value="<%= student.getYear() %>" required>
                    </div>
                    <div class="mb-2">
                        <label>Semester</label>
                        <input type="number" class="form-control" name="semester" value="<%= student.getSemester() %>" required>
                    </div>
                    <div class="d-flex justify-content-between">
                        <button type="button" class="btn btn-secondary" onclick="toggleEdit(false)">Cancel</button>
                        <button type="submit" class="btn btn-success">💾 Save</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Smooth scrolling for navbar links
    document.querySelectorAll('.student-dashboard-navbar .nav-link, .top-navbar .dropdown-item[href*="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            if (this.getAttribute('href').startsWith('#') && !this.dataset.bsToggle) {
                e.preventDefault();
                const targetId = this.getAttribute('href');
                const targetElement = document.querySelector(targetId);
                if (targetElement) {
                    const topNavbarHeight = document.querySelector('.top-navbar')?.offsetHeight || 70;
                    const studentNavbarHeight = document.querySelector('.student-dashboard-navbar')?.offsetHeight || 70;
                    const totalOffset = topNavbarHeight + studentNavbarHeight + 20;

                    window.scrollTo({
                        top: targetElement.offsetTop - totalOffset,
                        behavior: 'smooth'
                    });

                    // Update active state for student dashboard navbar links
                    if (this.classList.contains('nav-link')) {
                        document.querySelectorAll('.student-dashboard-navbar .nav-link').forEach(link => {
                            link.classList.remove('active');
                        });
                        this.classList.add('active');
                    }
                }
            }
            if (window.innerWidth <= 991) {
                const navbarCollapse = document.getElementById('navbarContent') || document.getElementById('topNavbarNav');
                if (navbarCollapse) {
                    const collapse = bootstrap.Collapse.getInstance(navbarCollapse) || new bootstrap.Collapse(navbarCollapse);
                    collapse.hide();
                }
            }
        });
    });

    // Loading animations
    document.addEventListener('DOMContentLoaded', function() {
        setTimeout(() => {
            document.getElementById('timetable-loading')?.classList.add('d-none');
            document.getElementById('timetable-content')?.classList.remove('d-none');
            document.getElementById('attendance-records-loading')?.classList.add('d-none');
            document.getElementById('attendance-records-content')?.classList.remove('d-none');
        }, 1000);

        // Logout success handling
        <% if ("logout".equals(success)) { %>
            console.log("Logout success detected, showing overlay...");
            document.getElementById('dashboard-content')?.style.display = 'none';
            document.querySelector('.top-navbar')?.style.display = 'none';
            document.querySelector('.student-dashboard-navbar')?.style.display = 'none';

            const successOverlay = document.getElementById('success-overlay');
            if (successOverlay) {
                successOverlay.style.display = 'flex';
            } else {
                console.error("Success overlay element not found!");
            }

            let countdown = 3;
            const countdownElement = document.getElementById('countdown');
            if (countdownElement) {
                countdownElement.textContent = countdown;
            } else {
                console.error("Countdown element not found!");
            }

            const countdownInterval = setInterval(() => {
                countdown--;
                if (countdownElement) {
                    countdownElement.textContent = countdown;
                }
                if (countdown <= 0) {
                    clearInterval(countdownInterval);
                    window.location.href = 'login.jsp';
                }
            }, 1000);
        <% } %>
    });

    // Filter functions
    function filterSubject(subject) {
        document.querySelectorAll('.subject-block').forEach(block => {
            block.style.display = (!subject || block.dataset.subject === subject) ? 'block' : 'none';
        });
    }

    function filterDate(date) {
        document.querySelectorAll('.date-block').forEach(block => {
            block.style.display = (!date || block.dataset.date === date) ? 'block' : 'none';
        });
    }

    // Toggle edit profile (Added from second JSP)
    function toggleEdit(enable) {
        document.getElementById('profileView').classList.toggle('d-none', enable);
        document.getElementById('editProfileForm').classList.toggle('d-none', !enable);
    }

    // Chart rendering
    <% if (attendanceList != null && !attendanceList.isEmpty()) { %>
        const chartColors = ['#34495e', '#e74c3c', '#f39c12', '#1abc9c', '#9b59b6', '#e67e22', '#2ecc71'];

        const overallData = {
            labels: ['Present', 'Absent'],
            datasets: [{
                data: [<%= presentClasses %>, <%= absentClasses %>],
                backgroundColor: [chartColors[6], chartColors[1]],
                hoverOffset: 10
            }]
        };

        const overallConfig = {
            type: 'doughnut',
            data: overallData,
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'bottom', labels: { font: { family: 'Poppins', size: 14 } } },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return context.label + ': ' + context.raw + ' classes';
                            }
                        }
                    }
                }
            }
        };

        new Chart(document.getElementById('overallAttendanceChart'), overallConfig);

        const subjectLabels = [
            <% for (String subj : attendanceBySubject.keySet()) { %>
                '<%= subj %>',
            <% } %>
        ];

        const subjectPercentages = [
            <% for (String subj : attendanceBySubject.keySet()) {
                List<Attendance> subjAtt = attendanceBySubject.get(subj);
                int subjTotal = subjAtt.size();
                long subjPresent = subjAtt.stream().filter(a -> "Present".equalsIgnoreCase(a.getStatus())).count();
                double subjPercentage = (subjTotal > 0) ? ((double) subjPresent / subjTotal) * 100 : 0.0;
            %>
                <%= String.format("%.2f", subjPercentage) %>,
            <% } %>
        ];

        const subjectBackgroundColors = subjectLabels.map((_, i) => chartColors[i % chartColors.length]);

        const subjectConfig = {
            type: 'bar',
            data: {
                labels: subjectLabels,
                datasets: [{
                    label: 'Attendance %',
                    data: subjectPercentages,
                    backgroundColor: subjectBackgroundColors,
                    borderColor: subjectBackgroundColors,
                    borderWidth: 1,
                    borderRadius: 10
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { beginAtZero: true, max: 100, title: { display: true, text: 'Percentage (%)', font: { family: 'Poppins' } } },
                    x: { title: { display: true, text: 'Subject', font: { family: 'Poppins' } } }
                },
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return context.dataset.label + ': ' + context.raw.toFixed(2) + '%';
                            }
                        }
                    }
                }
            }
        };

        new Chart(document.getElementById('subjectAttendanceChart'), subjectConfig);
    <% } %>
</script>
</body>
<jsp:include page="/footer.jsp"/>
</html>