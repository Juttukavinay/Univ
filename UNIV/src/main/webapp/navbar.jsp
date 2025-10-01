<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Faculty" %>
<%@ page import="dao.DepartmentDAO" %>
<%@ page import="model.Department" %>
<%@ page import="java.util.List" %>
<%@ page import="dao.FacultyDAO" %>
<%@ page session="true" %>

<%
    // Session check for 'user' and redirection.
    // This block MUST be at the very top of any JSP that includes this navbar.
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String role = user.getRole();
    int deptId = user.getDeptId();
    String deptName = "";
    try {
        // Corrected: Using DepartmentDAO to get the department name by ID
    	deptName = DepartmentDAO.getDeptNameById(deptId);

    } catch (Exception e) {
        deptName = "Unknown";
        System.err.println("Error fetching department name in navbar.jsp: " + e.getMessage());
    }
%>

<%--
    This JSP is designed to be INCLUDED at the top of other JSPs (e.g., facultyDashboard.jsp).
    It provides common CSS, HTML for the navbars, and global JavaScript.
    NOTE: HTML head/body tags are OMITTED here as they should be in the MAIN JSP file.
--%>

<%-- CSS Links --%>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet"> <%-- For Bootstrap Icons like 'bi bi-power' --%>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>
    /* Global CSS Variables (for consistency, if needed elsewhere) */
    :root {
        --primary-blue-dark: #0056b3;
        --secondary-text-color: #6c757d;
        --dark-navbar-bg: #2c3e50; /* A deep, dark blue-grey for the stylish navbar */
        --dark-navbar-link-color: rgba(255, 255, 255, 0.9);
        --dark-navbar-link-hover-color: white;
        --dark-navbar-underline-color: white; /* White underline on hover */
        --dark-navbar-toggler-icon-filter: brightness(0) invert(1);
    }

    /* --- Top Navbar Styling (White Background) --- */
    .top-navbar {
        background-color: #ffffff; /* White background */
        box-shadow: 0 2px 5px rgba(0,0,0,0.05); /* Subtle shadow */
        padding: 0.5rem 1.5rem; /* Adjusted padding */
        font-family: 'Poppins', sans-serif;
        border-bottom: 1px solid #e0e0e0; /* A light border at the bottom */
    }
    .top-navbar .navbar-brand {
        display: flex;
        align-items: center;
        color: #333 !important; /* Darker text for white background */
        font-weight: 600;
        font-size: 1.1rem; /* Slightly smaller for the top bar brand */
    }
    .top-navbar .navbar-brand img {
        max-height: 45px; /* Slightly larger logo for the main brand */
        margin-right: 15px;
    }
    .university-info {
        display: flex;
        flex-direction: column;
        line-height: 1.2;
    }
    .university-info .main-title {
        font-size: 1.2rem; /* Larger font for main title */
        font-weight: 700; /* Bolder */
        color: #007bff; /* Primary blue for main title */
        text-transform: uppercase; /* Match the original look */
    }
    .university-info .address {
        font-size: 0.8rem; /* Smaller for address */
        font-weight: 500;
        color: var(--secondary-text-color); /* Greyish for address */
    }
    .top-navbar .quick-links .nav-link {
        color: var(--secondary-text-color) !important;
        font-size: 0.85rem;
        padding: 0.2rem 0.6rem;
        transition: color 0.3s ease;
    }
    .top-navbar .quick-links .nav-link:hover {
        color: #007bff !important;
        background-color: transparent; /* No background change on hover for quick links */
    }
    @media (max-width: 991.98px) {
        .top-navbar .university-info {
            align-items: flex-start;
        }
        .top-navbar .university-info .main-title {
            font-size: 1rem;
        }
        .top-navbar .university-info .address {
            font-size: 0.7rem;
        }
        .top-navbar .quick-links {
            padding-top: 10px; /* Space for collapsed quick links */
        }
    }


    /* --- Stylish Bottom Navbar Styling (Dark Background with White Underline) --- */
    .bottom-navbar {
        background-color: var(--dark-navbar-bg); /* Dark background */
        box-shadow: 0 4px 10px rgba(0,0,0,0.25);
        font-family: 'Poppins', sans-serif;
        padding: 0.8rem 1.5rem;
        position: sticky; /* Sticky positioning for bottom navbar */
        top: 0; /* Sticks to the top of the viewport when scrolled */
        z-index: 1030; /* Below the loading bar, above page content */
    }
    /* If you want BOTH navbars to be always visible at the top, use `position: fixed` for both.
       For .top-navbar: position: fixed; top: 0; width: 100%;
       For .bottom-navbar: position: fixed; top: [height of top-navbar]; width: 100%;
    */
    .bottom-navbar .navbar-brand {
        display: none; /* Hidden as per previous design for the bottom bar */
    }
    .bottom-navbar .nav-link {
        font-weight: 500;
        padding: 0.6rem 1.1rem;
        transition: all 0.3s ease;
        color: var(--dark-navbar-link-color) !important;
        border-radius: 8px;
        position: relative; /* Needed for the underline effect */
        overflow: hidden; /* Ensures underline doesn't go outside */
    }

    /* White underline effect on hover */
    .bottom-navbar .nav-link::after {
        content: '';
        position: absolute;
        bottom: 0;
        left: 0;
        width: 100%;
        height: 2px; /* Thickness of the underline */
        background-color: var(--dark-navbar-underline-color);
        transform: translateX(-100%); /* Start off-screen to the left */
        transition: transform 0.3s ease-out; /* Slide in transition */
    }

    .bottom-navbar .nav-link:hover::after,
    .bottom-navbar .nav-link.active::after {
        transform: translateX(0); /* Slide in from left */
    }

    .bottom-navbar .nav-link.active,
    .bottom-navbar .nav-link:hover {
        background-color: rgba(255, 255, 255, 0.1); /* Subtle background on hover/active */
        color: var(--dark-navbar-link-hover-color) !important;
    }

    .bottom-navbar .navbar-text {
        margin-right: 1.5rem;
        font-size: 0.95rem;
        color: var(--dark-navbar-link-color) !important; /* Matches link color for consistency */
        font-weight: 400;
    }
    .bottom-navbar .navbar-text strong {
        font-weight: 600;
    }
    .bottom-navbar .btn-outline-light { /* Changed to btn-outline-light for dark background */
        padding: 0.5rem 1.2rem;
        font-size: 0.95rem;
        border-radius: 8px;
        color: white !important; /* White text */
        border-color: rgba(255, 255, 255, 0.5) !important; /* White border with transparency */
        transition: all 0.3s ease;
    }
    .bottom-navbar .btn-outline-light:hover {
        background-color: rgba(255, 255, 255, 0.1) !important; /* Subtle hover background */
        color: white !important;
        border-color: white !important;
    }

    /* Navbar Toggler Styles (for mobile) */
    .bottom-navbar .navbar-toggler {
        border-color: rgba(255, 255, 255, 0.4);
    }
    .bottom-navbar .navbar-toggler-icon {
        filter: var(--dark-navbar-toggler-icon-filter); /* Invert for dark background */
    }
    .bottom-navbar .navbar-collapse {
        background-color: var(--dark-navbar-bg); /* Match background for collapsed menu */
        border-radius: 8px;
        margin-top: 5px;
        padding: 10px 15px;
    }
    @media (min-width: 992px) {
        .bottom-navbar .navbar-collapse {
            background: none;
            margin-top: 0;
            padding: 0;
        }
    }


    /* Loading bar at top */
    #loading-bar {
        height: 3px;
        background-color: #f1c40f;
        width: 0%;
        position: fixed;
        top: 0;
        left: 0;
        z-index: 1050; /* Ensure it's above both navbars */
        transition: width 0.4s ease;
    }

    /* Search input styling */
    .search-container {
        display: flex;
        align-items: center;
        border: 1px solid #ced4da;
        border-radius: 0.25rem;
        padding: 0.25rem 0.5rem;
        background-color: #f8f9fa;
    }
    .search-container input {
        border: none;
        outline: none;
        box-shadow: none;
        background-color: transparent;
        font-size: 0.9rem;
    }
    .search-container .fa-search {
        color: #6c757d;
        margin-right: 5px;
    }
    .top-navbar .search-container {
        border: none; /* No border for top navbar search */
        background-color: transparent;
        padding: 0;
    }
    .top-navbar .search-container input {
        border-bottom: 1px solid #ced4da; /* Only bottom border */
        border-radius: 0;
        padding: 0.25rem 0;
    }
    .top-navbar .search-container input:focus {
        border-color: #007bff;
    }

</style>

<div id="loading-bar"></div>

<nav class="navbar navbar-expand-lg top-navbar">
    <div class="container-fluid">
        <a class="navbar-brand" href="#" > <%-- Link to original JNTU-GV site --%>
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
                <li class="nav-item">
                    <a class="nav-link" href="#">Anti-Ragging</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#">Ideaclub</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#">GreenCampus</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#">Molis</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#">Events</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#">Yogandhra</a>
                </li>
            </ul>
            <%-- Simple Search Input for the top bar --%>
            <form class="d-flex ms-lg-3 mt-2 mt-lg-0" role="search">
                <div class="search-container">
                    <i class="fas fa-search"></i>
                    <input class="form-control me-2" type="search" placeholder="Search..." aria-label="Search">
                </div>
            </form>
        </div>
    </div>
</nav>

<nav class="navbar navbar-expand-lg bottom-navbar">
    <div class="container-fluid">
        <%-- The brand is hidden here as per the design --%>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#bottomNavbarNav" aria-controls="bottomNavbarNav" aria-expanded="false" aria-label="Toggle bottom navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="bottomNavbarNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">

                <%-- Conditional links for Admin/HOD roles --%>
                <% if ("Admin".equals(role) || "HOD".equals(role)) { %>
                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("admin.jsp") || request.getRequestURI().contains("hodDashboard") ? "active" : "" %>"
                           href="<%= role.equals("Admin") ? "admin.jsp" : "hodDashboard" %>">Home</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("viewstudents.jsp") ? "active" : "" %>" href="viewstudents.jsp">View Students</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("viewFaculty.jsp") ? "active" : "" %>" href="viewFaculty.jsp">View Faculty</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("ViewSubjects") ? "active" : "" %>" href="ViewSubjects">View Subjects</a>
                    </li>

                    <% if ("HOD".equals(role)) { %>
                        <li class="nav-item">
                            <a class="nav-link <%= request.getRequestURI().contains("addTimetableHOD.jsp") ? "active" : "" %>" href="addTimetableHOD.jsp">Add Timetable</a>
                        </li>
                    <% } else { %>
                        <li class="nav-item">
                            <a class="nav-link <%= request.getRequestURI().contains("addTimetable.jsp") ? "active" : "" %>" href="addTimetable.jsp">Add Timetable</a>
                        </li>
                    <% } %>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("ViewTimetableServlet") ? "active" : "" %>" href="ViewTimetableServlet">View Timetable</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("ViewAttendanceServlet") ? "active" : "" %>" href="ViewAttendanceServlet">View Attendance</a>
                    </li>

                    <% if ("Admin".equals(role)) { %>
                        <li class="nav-item">
                            <a class="nav-link <%= request.getRequestURI().contains("viewDepartments") ? "active" : "" %>" href="viewDepartments">Departments</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link <%= request.getRequestURI().contains("uploadAndDisplayStudents.jsp") ? "active" : "" %>" href="uploadAndDisplayStudents.jsp">CSV Upload</a>
                        </li>
                    <% } %>
                <% } else { %> <%-- These links are for regular Faculty only --%>
                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("facultyDashboard") ? "active" : "" %>" href="facultyDashboard">Dashboard</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("editFacultyProfile.jsp") ? "active" : "" %>" href="editFacultyProfile.jsp">Edit Profile</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link <%= request.getRequestURI().contains("ViewMarkedAttendanceServlet") ? "active" : "" %>" href="ViewMarkedAttendanceServlet">View My Attendance</a>
                    </li>
                <% } %>

            </ul>

            <span class="navbar-text me-3">
                Logged in as: <strong><%= user.getFacultyName() %></strong>
                (<%= role.equals("HOD") ? "HOD - " + deptName : ("Admin".equals(role) ? "Super Admin" : "Faculty") %>)
            </span>
            <%-- Logout button, shown for all roles --%>
        
    <!-- Logout Form (unchanged structure) -->
<!-- Mobile View Logout -->
<li class="nav-item d-lg-none">
    <a href="#" class="nav-link text-light" onclick="confirmLogoutMobile(event)">
        <i class="bi bi-power"></i> Logout
    </a>
</li>

<!-- Desktop View Logout -->
<li class="nav-item d-none d-lg-block ms-2">
    <form id="logoutForm" action="LogoutServlet" method="get" onsubmit="return confirmLogout(event);" class="d-flex align-items-center">
        <button type="submit" class="btn btn-danger btn-sm shadow-sm px-3 rounded-pill" data-bs-toggle="tooltip" title="Secure Logout">
            <i class="bi bi-box-arrow-right me-1"></i> Logout
        </button>
    </form>
</li>
        </div>
    </div>
</nav>

<%-- JavaScript includes (should ideally be at the very end of the <body> in the MAIN JSP file) --%>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

<script>
function confirmLogout(event) {
    event.preventDefault();
    Swal.fire({
        title: 'Are you sure?',
        text: "You will be logged out!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#198754',
        cancelButtonColor: '#d33',
        confirmButtonText: '<i class="bi bi-check-circle-fill"></i> Yes, Logout',
        cancelButtonText: 'Cancel'
    }).then((result) => {
        if (result.isConfirmed) {
            Swal.fire({
                title: 'Logged Out!',
                text: 'You have been securely logged out.',
                icon: 'success',
                timer: 1200,
                showConfirmButton: false
            }).then(() => {
                document.getElementById("logoutForm").submit();
            });
        }
    });
    return false;
}

// For anchor tag logout (mobile)
function confirmLogoutMobile(event) {
    event.preventDefault();
    Swal.fire({
        title: 'Are you sure?',
        text: "You will be logged out!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#198754',
        cancelButtonColor: '#d33',
        confirmButtonText: '<i class="bi bi-check-circle-fill"></i> Yes, Logout',
        cancelButtonText: 'Cancel'
    }).then((result) => {
        if (result.isConfirmed) {
            // Redirect manually
            Swal.fire({
                title: 'Logged Out!',
                text: 'You have been securely logged out.',
                icon: 'success',
                timer: 1200,
                showConfirmButton: false
            }).then(() => {
                window.location.href = 'LogoutServlet';
            });
        }
    });
}
// Optional: enable Bootstrap tooltips
document.addEventListener("DOMContentLoaded", function () {
    const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.forEach(function (tooltipTriggerEl) {
        new bootstrap.Tooltip(tooltipTriggerEl);
    });
});
    const links = document.querySelectorAll(".bottom-navbar a.nav-link, .bottom-navbar button.btn");
    const loadingBar = document.getElementById("loading-bar");

    links.forEach(link => {
        link.addEventListener("click", (event) => {
            // Check if the link is a valid navigation link (not a toggle, etc.)
            // Also ensure it's not a logout button, as its action is handled by form submission
            if (link.getAttribute('href') && link.getAttribute('href') !== '#' && !link.dataset.bsToggle && link.tagName.toLowerCase() !== 'button') {
                loadingBar.style.width = "0%";
                loadingBar.style.display = "block";
                let width = 0;
                const interval = setInterval(() => {
                    width += 10;
                    loadingBar.style.width = width + "%";
                    if (width >= 100) {
                        clearInterval(interval);
                    }
                }, 30);
            }
        });
    });

    // Finish on page load
    window.addEventListener("load", () => {
        loadingBar.style.width = "100%";
        setTimeout(() => {
            loadingBar.style.display = "none";
            loadingBar.style.width = "0%";
        }, 500);
    });

    // Handle initial active state on page load for the bottom navbar
    document.addEventListener('DOMContentLoaded', function() {
        const currentPath = window.location.pathname;
        const navLinks = document.querySelectorAll('.bottom-navbar .nav-link'); // Target only bottom navbar links

        navLinks.forEach(link => {
            link.classList.remove('active'); // Remove active from all first
            let linkHref = link.getAttribute('href');
            if (linkHref) {
                // Adjust for servlet paths vs. direct JSP paths
                if (linkHref.startsWith("ViewSubjects") && currentPath.includes("ViewSubjects")) {
                     link.classList.add('active');
                } else if (linkHref.startsWith("ViewTimetableServlet") && currentPath.includes("ViewTimetableServlet")) {
                    link.classList.add('active');
                } else if (linkHref.startsWith("ViewAttendanceServlet") && currentPath.includes("ViewAttendanceServlet")) {
                    link.classList.add('active');
                } else if (linkHref.startsWith("ViewMarkedAttendanceServlet") && currentPath.includes("ViewMarkedAttendanceServlet")) {
                    link.classList.add('active');
                } else if (linkHref.startsWith("viewDepartments") && currentPath.includes("viewDepartments")) {
                    link.classList.add('active');
                } else if (currentPath.includes(linkHref)) { // For direct JSP paths
                    link.classList.add('active');
                }
            }
        });

        // Special handling for Home link to match "admin.jsp" or "hodDashboard"
        const homeLink = document.querySelector('.bottom-navbar .nav-item a[href*="admin.jsp"], .bottom-navbar .nav-item a[href*="hodDashboard"]');
        if (homeLink) {
            if (currentPath.includes("admin.jsp") || currentPath.includes("hodDashboard")) {
                homeLink.classList.add('active');
            } else {
                 homeLink.classList.remove('active'); // Ensure it's not active if on another page
            }
        }
        // Special handling for Faculty Dashboard link (if 'Home' isn't specific enough for faculty)
        const facultyDashboardLink = document.querySelector('.bottom-navbar .nav-item a[href="facultyDashboard"]');
        if (facultyDashboardLink && currentPath.includes("facultyDashboard")) {
             facultyDashboardLink.classList.add('active');
        } else if (facultyDashboardLink) {
             facultyDashboardLink.classList.remove('active');
        }

    });
</script>