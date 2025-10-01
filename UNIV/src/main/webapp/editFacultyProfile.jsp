<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Faculty" %>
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
    // 'user' is assumed to be available from navbar.jsp.
    // If navbar.jsp *doesn't* handle redirection for null user,
    // you might still need a check here, but based on your request,
    // we're assuming navbar.jsp makes 'user' available and performs necessary checks.
    // However, including the check here for robustness if navbar.jsp's role-specific redirection is minimal.
    if (user == null || !"Faculty".equals(user.getRole())) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit Faculty Profile</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%-- Bootstrap CSS and FontAwesome are typically included once in navbar.jsp. --%>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
       body {
    background: #f8f9fa;
    font-family: 'Poppins', sans-serif;
    /* Removed padding-top to avoid extra space below navbar */
}

.main-content-area {
    /* Removed margin-top if navbar already provides spacing */
}
       

        .edit-profile-card {
            background: linear-gradient(135deg, #ffffff 0%, #f0f8ff 100%); /* Similar to profile-card on dashboard */
            border-radius: 20px; /* Consistent with dashboard cards */
            overflow: hidden;
            box-shadow: 0 8px 25px rgba(0,0,0,0.08); /* Consistent with dashboard cards */
            padding: 30px;
            transition: all 0.3s ease;
            max-width: 550px; /* Slightly wider than before for better form layout */
            margin: auto; /* Center the card */
            animation: fadeInUp 0.7s ease forwards;
        }

        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .section-title { /* Adopted from dashboard.jsp */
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


        .btn-back {
            margin-bottom: 1.5rem;
            background: transparent;
            border: none;
            color: #0d6efd; /* Use primary blue for consistency */
            font-weight: 600;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            padding-left: 0; /* Remove default button padding */
        }

        .btn-back:hover {
            color: #0a58ca; /* Darker shade on hover */
            text-decoration: underline;
        }

        .form-floating > label {
            font-weight: 500; /* Slightly lighter than before, consistent with Poppins */
            color: #555;
        }

        .form-control:focus {
            box-shadow: 0 0 0.25rem rgba(13, 110, 253, 0.25); /* Bootstrap primary focus shadow */
            border-color: #0d6efd; /* Bootstrap primary border color */
        }

        .btn-primary {
            width: 100%;
            padding: 0.75rem; /* Slightly more padding */
            font-weight: 600;
            border-radius: 0.5rem; /* Match bootstrap defaults */
            background-color: #0d6efd; /* Bootstrap primary blue */
            border: none;
            transition: background-color 0.3s ease;
        }

        .btn-primary:hover {
            background-color: #0a58ca; /* Darker primary blue on hover */
        }

        .alert {
            border-radius: 0.5rem; /* Match bootstrap defaults */
            font-weight: 500;
            text-align: center;
            margin-top: 1rem; /* Spacing below title */
        }

        #pwd-strength {
            height: 6px;
            border-radius: 4px;
            background: #eee;
            margin-top: 0.25rem;
            transition: background-color 0.3s ease;
        }

        #pwd-strength.weak { background-color: #dc3545; }
        #pwd-strength.medium { background-color: #ffc107; }
        #pwd-strength.strong { background-color: #28a745; }
    </style>
</head>
<body>

<%-- The content of navbar.jsp is inserted here at compile time. --%>
<%-- It is expected to handle user session and provide 'user' variable. --%>


<div class="container main-content-area">
    <div class="edit-profile-card" role="main" aria-labelledby="editProfileTitle">
     <a href="facultyDashboard" class="btn btn-secondary btn-back" aria-label="Go back to dashboard">
    <i class="fas fa-arrow-left me-2"></i> Back to Dashboard
</a>
     

        <h4 class="section-title text-center">Edit Profile</h4>

        <% if (msg != null) { %>
            <div class="alert alert-info mt-3" role="alert"><%= msg %></div>
        <% } %>

        <form id="editForm" action="EditFacultyProfileServlet" method="post" novalidate class="mt-4">
            <input type="hidden" name="facultyId" value="<%= user.getFacultyId() %>">
            <input type="hidden" name="role" value="<%= user.getRole() %>">
            <input type="hidden" name="deptId" value="<%= user.getDeptId() %>">

            <div class="form-floating mb-3">
                <input type="text" class="form-control" id="facultyName" name="facultyName"
                       value="<%= user.getFacultyName() %>" placeholder="Full Name" required minlength="3" maxlength="50">
                <label for="facultyName">Full Name</label>
                <div class="invalid-feedback">Please enter your name (3-50 characters).</div>
            </div>

            <div class="form-floating mb-3">
                <input type="email" class="form-control" id="email" name="email"
                       value="<%= user.getEmail() %>" placeholder="Email address" required>
                <label for="email">Email address</label>
                <div class="invalid-feedback">Please provide a valid email address.</div>
            </div>

            <div class="form-floating mb-1">
                <input type="password" class="form-control" id="password" name="password"
                       value="<%= user.getPassword() %>" placeholder="Password" required minlength="6"
                       oninput="checkPasswordStrength()">
                <label for="password">Password</label>
                <div id="pwd-strength"></div>
                <div class="invalid-feedback">Password must be at least 6 characters.</div>
            </div>

            <div class="form-check mb-3">
                <input class="form-check-input" type="checkbox" id="showPassword" onclick="togglePassword()">
                <label class="form-check-label" for="showPassword">Show Password</label>
            </div>

            <small class="text-muted mb-4 d-block text-center">Edit password only if you want to change it.</small>

            <button type="submit" class="btn btn-primary" id="submitBtn">Update Profile</button>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    function togglePassword() {
        const pwd = document.getElementById('password');
        pwd.type = pwd.type === 'password' ? 'text' : 'password';
    }

    function checkPasswordStrength() {
        const pwd = document.getElementById('password').value;
        const meter = document.getElementById('pwd-strength');
        meter.className = '';
        if (pwd.length >= 6 && /(?=.*[0-9])(?=.*[a-zA-Z])/.test(pwd)) {
            meter.classList.add('strong');
        } else if (pwd.length >= 6) {
            meter.classList.add('medium');
        } else if (pwd.length > 0) {
            meter.classList.add('weak');
        }
    }

    document.addEventListener('DOMContentLoaded', () => {
        const form = document.getElementById('editForm');
        const submitBtn = document.getElementById('submitBtn');

        // Function to check form validity and enable/disable button
        const validateForm = () => {
            const facultyName = document.getElementById('facultyName');
            const email = document.getElementById('email');
            const password = document.getElementById('password');

            let isValid = true;

            // Validate Faculty Name
            if (facultyName.value.length < 3 || facultyName.value.length > 50) {
                facultyName.classList.add('is-invalid');
                isValid = false;
            } else {
                facultyName.classList.remove('is-invalid');
            }

            // Validate Email
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailRegex.test(email.value)) {
                email.classList.add('is-invalid');
                isValid = false;
            } else {
                email.classList.remove('is-invalid');
            }

            // Validate Password
            // Password is "required" on initial load due to value="<%= user.getPassword() %>"
            // If the user clears it, or it's empty initially, then validate its length.
            // Assuming it's okay to send the existing password if not changed.
            // If the password field is changed, it must meet the minLength.
            if (password.value.length < 6) {
                password.classList.add('is-invalid');
                isValid = false;
            } else {
                password.classList.remove('is-invalid');
            }

            submitBtn.disabled = !isValid;
        };

        // Add event listeners for instant validation feedback
        form.querySelectorAll('input').forEach(input => {
            input.addEventListener('input', validateForm);
        });

        // Initial validation on page load
        validateForm();
    });
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>