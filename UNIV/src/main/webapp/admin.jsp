<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="model.Department" %>
<%@ page import="dao.DepartmentDAO" %>
<%@ page import="model.Faculty" %>
<%@ page session="true" %>

<%
    // Session check for Admin role
    Faculty admin = (Faculty) session.getAttribute("user");
    if (admin == null || !"Admin".equals(admin.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Fetch departments
    DepartmentDAO departmentDAO = new DepartmentDAO();
    List<Department> departments = departmentDAO.getAllDepartments();
    if (departments == null) {
        departments = new ArrayList<>(); // Ensure it's never null
    }

    // Check for messages from previous requests
    String successMessage = (String) request.getSession().getAttribute("deptSuccess");
    String errorMessage = (String) request.getSession().getAttribute("deptError");
    // Clear messages from session immediately after retrieval to prevent re-display on refresh
    request.getSession().removeAttribute("deptSuccess");
    request.getSession().removeAttribute("deptError");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Departments</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            /* Pure white background with a very subtle hint for backdrop-filter */
            background: linear-gradient(135deg, #f0f2f5 0%, #ffffff 100%); 
            font-family: 'Poppins', sans-serif;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            color: #333; /* Default dark text for the page */
        }

        /* General Glass Card Style */
        .glass-card {
            background: rgba(255, 255, 255, 0.85); /* More opaque white for better contrast on white BG */
            border-radius: 20px;
            padding: 2.5rem;
            /* Pronounced shadow for depth on white background */
            box-shadow: 0 15px 50px 0 rgba(0, 0, 0, 0.1); 
            backdrop-filter: blur(8px); /* Subtle blur, mainly for visual depth */
            -webkit-backdrop-filter: blur(8px);
            border: 1px solid rgba(220, 220, 220, 0.7); /* Clearer, light grey border */
            color: #333; /* Dark text for content inside glass cards */
            transition: all 0.3s ease;
        }

        /* Specific styles for the Add Department Card */
        .add-dept-card .card-header {
            background: rgba(255, 255, 255, 0.95); /* Almost solid white header */
            border-bottom: 1px solid rgba(220, 220, 220, 0.9); /* Clear border */
            padding: 1.5rem 2.5rem;
            border-radius: 20px 20px 0 0;
            color: #333; /* Dark text for header */
            font-weight: 600;
        }

        /* Specific styles for Department Listing Cards */
        .dept-item-card {
            background: rgba(255, 255, 255, 0.8); /* Slightly less opaque than main card */
            border-radius: 15px;
            padding: 1.5rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.08); /* Lighter shadow for list items */
            backdrop-filter: blur(6px); /* Subtle blur */
            -webkit-backdrop-filter: blur(6px);
            border: 1px solid rgba(220, 220, 220, 0.6); /* Clearer border */
            color: #333;
            height: 100%;
            cursor: pointer;
        }
        .dept-item-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.15); /* More pronounced shadow on hover */
            background: rgba(255, 255, 255, 0.95); /* Almost solid white on hover */
        }

        /* Form Controls within Glass Cards */
        .form-control, .form-select {
            background-color: #ffffff; /* Solid white background for inputs */
            border: 1px solid #ced4da; /* Standard light grey border */
            color: #333; /* Dark text input */
            border-radius: 10px;
            padding: 0.85rem 1.25rem;
            transition: all 0.3s ease;
        }
        .form-control::placeholder, .form-select option {
            color: #6c757d; /* Standard grey placeholder text */
        }
        .form-control:focus, .form-select:focus {
            border-color: #007bff; /* Bootstrap blue on focus */
            box-shadow: 0 0 0 0.25rem rgba(0, 123, 255, 0.25); /* Standard blue focus shadow */
            background-color: #ffffff;
            color: #333;
        }

        /* Labels within Glass Cards */
        .form-label {
            font-weight: 500;
            color: #495057; /* Dark label color */
        }

        /* Custom Button Styles (retaining blue gradient) */
        .btn-primary {
            background: linear-gradient(45deg, #007bff, #0056b3); /* Vibrant blue gradient */
            border: none;
            padding: 0.85rem 1.5rem;
            border-radius: 10px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 6px 15px rgba(0, 123, 255, 0.3); /* Blue shadow */
            color: white; /* White text on blue button */
        }
        .btn-primary:hover {
            background: linear-gradient(45deg, #0056b3, #007bff); /* Inverted blue gradient on hover */
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0, 123, 255, 0.5);
        }

        /* Alert Styles */
        .alert {
            border-radius: 12px;
            font-weight: 500;
            text-shadow: none;
            background-color: #ffffff; /* Alerts are solid white */
            border: 1px solid rgba(0,0,0,0.1);
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        .alert-success {
            color: #155724;
            background-color: #d4edda;
            border-color: #c3e6cb;
        }
        .alert-danger {
            color: #721c24;
            background-color: #f8d7da;
            border-color: #f5c6cb;
        }
        .alert-info {
            color: #0c5460;
            background-color: #d1ecf1;
            border-color: #bee5eb;
        }

        h2, h4, h5 {
            font-weight: 600;
            color: #333; /* All headers are dark */
            text-shadow: none; /* No text shadow on dark text */
        }
        p {
             color: #495057; /* Dark text for paragraphs */
        }
        
        /* Ensure navbar doesn't interfere with fixed layout */
        .navbar {
            position: sticky;
            top: 0;
            z-index: 1000;
        }

        /* Responsive Adjustments for 4K and large screens */
        @media (min-width: 1920px) {
            .container {
                max-width: 1600px;
            }
            .glass-card {
                padding: 3.5rem;
                border-radius: 25px;
            }
            .add-dept-card .card-header {
                padding: 2rem 3.5rem;
            }
            .dept-item-card {
                padding: 2.5rem;
                border-radius: 20px;
            }
            h2 { font-size: 2.8rem; }
            h4 { font-size: 2rem; }
            h5 { font-size: 1.8rem; }
            .form-control, .form-select, .btn-primary {
                font-size: 1.15rem;
                padding: 1rem 2rem;
            }
        }

        @media (min-width: 3840px) { /* 4K */
            .container {
                max-width: 2400px;
            }
            .glass-card {
                padding: 5rem;
                border-radius: 35px;
            }
            .add-dept-card .card-header {
                padding: 3rem 5rem;
            }
            .dept-item-card {
                padding: 3.5rem;
                border-radius: 25px;
            }
            h2 { font-size: 3.5rem; }
            h4 { font-size: 2.5rem; }
            h5 { font-size: 2.2rem; }
            .form-control, .form-select, .btn-primary {
                font-size: 1.4rem;
                padding: 1.25rem 2.5rem;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container mt-5 mb-5">
        <div class="glass-card mb-5 add-dept-card">
            <div class="card-header text-center">
                <h2>Welcome, <%= admin.getFacultyName() %> (Admin)</h2>
            </div>
            <div class="card-body">
                <h4 class="text-center mb-4">Create New Department</h4>
                <form action="addDepartment" method="post" class="row g-3">
                    <div class="col-md-12 mb-4">
                        <label for="deptName" class="form-label">Department Name</label>
                        <input type="text" class="form-control" id="deptName" name="deptName" placeholder="e.g., Computer Science Engineering" required>
                    </div>

                    <div class="col-12">
                        <button type="submit" class="btn btn-primary w-100">Add Department</button>
                    </div>
                </form>

                <%-- Display messages from session --%>
                <% if (successMessage != null) { %>
                    <div class="alert alert-success mt-4 text-center"><%= successMessage %></div>
                <% } else if (errorMessage != null) { %>
                    <div class="alert alert-danger mt-4 text-center"><%= errorMessage %></div>
                <% } %>
            </div>
        </div>

        <h3 class="mb-4 text-center" style="color: #333;">
            Existing Departments
        </h3>
        <% if (!departments.isEmpty()) { %>
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-4">
                <% for (Department dept : departments) { %>
                    <div class="col">
                        <a href="viewDepartment.jsp?deptId=<%= dept.getDeptId() %>" class="text-decoration-none">
                            <div class="card dept-item-card d-flex flex-column justify-content-center align-items-center">
                                <h5 class="mb-2 text-center"><%= dept.getDeptName() %></h5>
                                <p class="mb-0 text-center">ID: <%= dept.getDeptId() %></p>
                            </div>
                        </a>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="alert alert-info text-center mt-4 glass-card">No departments available yet.</div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>