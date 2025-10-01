<%@ page import="dao.SubjectDAO" %>
<%@ page import="model.Subject" %>
<%@ page session="true" %>
<%@ page import="model.Faculty" %>

<%
    // --- Existing Java Logic (Preserved) ---
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null || !"Admin".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    String subjectId = request.getParameter("subjectId");
    if (subjectId == null) {
        response.sendRedirect("subjectList.jsp");
        return;
    }

    Subject subject = SubjectDAO.getSubjectById(Integer.parseInt(subjectId));
    if (subject == null) {
        response.sendRedirect("subjectList.jsp");
        return;
    }
    // --- End Existing Java Logic ---
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Subject</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Poppins', sans-serif; /* Consistent font */
            background: linear-gradient(135deg, #f0f2f5 0%, #ffffff 100%); /* Consistent "Max White" background */
            min-height: 100vh;
            color: #333; /* Dark text for readability on light background */
            transition: background-color 0.3s, color 0.3s;
        }

        /* General Card Styling (iOS-like glassmorphism) */
        .card {
            background: rgba(255, 255, 255, 0.85); /* More opaque white for better contrast */
            border-radius: 20px;
            padding: 2.5rem; /* More generous padding */
            box-shadow: 0 15px 50px 0 rgba(0, 0, 0, 0.1); /* Pronounced, soft shadow for depth */
            backdrop-filter: blur(8px); /* Subtle blur effect */
            -webkit-backdrop-filter: blur(8px);
            border: 1px solid rgba(220, 220, 220, 0.7); /* Light grey border for definition */
            color: #333; /* Dark text within cards */
            transition: all 0.3s ease;
        }

        /* Heading Styling */
        h2 {
            font-weight: 600;
            color: #212529; /* Darker heading for contrast */
            margin-bottom: 2rem; /* More space below heading */
            text-align: center; /* Center the heading */
        }

        /* Form Label Styling */
        .form-label {
            font-weight: 500;
            color: #495057; /* Slightly darker grey for labels */
            margin-bottom: 0.5rem; /* Small gap between label and input */
        }

        /* Form Control Styling (Inputs) */
        .form-control {
            border-radius: 12px; /* More rounded corners */
            border: 1px solid #ced4da; /* Default Bootstrap border color */
            padding: 0.8rem 1rem; /* More vertical padding for taller inputs */
            box-shadow: inset 0 1px 3px rgba(0, 0, 0, 0.05); /* Subtle inner shadow */
            transition: all 0.3s ease; /* Smooth transitions */
            background-color: #f8f9fa; /* Light background for inputs */
        }
        .form-control:focus {
            border-color: #86b7fe; /* Standard Bootstrap focus blue */
            box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.25), inset 0 1px 3px rgba(0, 0, 0, 0.05); /* Enhanced focus shadow */
            background-color: #fff; /* White background on focus */
        }

        /* Button Styling */
        .btn {
            border-radius: 15px; /* More rounded buttons */
            padding: 0.8rem 1.5rem; /* Generous padding */
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1); /* Soft button shadow */
        }
        .btn-primary {
            background-color: #007bff;
            border-color: #007bff;
        }
        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #0056b3;
            transform: translateY(-2px); /* Lift effect on hover */
            box-shadow: 0 8px 20px rgba(0, 123, 255, 0.25); /* Enhanced shadow on hover */
        }
        .btn-secondary {
            background-color: #6c757d;
            border-color: #6c757d;
        }
        .btn-secondary:hover {
            background-color: #5a6268;
            border-color: #545b62;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(108, 117, 125, 0.25);
        }

        /* Container Padding */
        .container {
            padding-top: 3rem; /* More space from navbar */
            padding-bottom: 3rem;
            max-width: 600px; /* Constrain width for a cleaner look */
        }

        /* Responsive adjustments for large screens */
        @media (min-width: 992px) {
            .container {
                padding-top: 5rem; /* More space from navbar on larger screens */
                max-width: 700px;
            }
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container">
    <div class="card">
        <h2 class="card-title text-center">Edit Subject</h2>
        <form action="EditSubjectServlet" method="post">
            <input type="hidden" name="subjectId" value="<%= subject.getSubjectId() %>">

            <div class="mb-3">
                <label for="courseCode" class="form-label">Course Code</label>
                <input type="text" class="form-control" id="courseCode" name="courseCode" value="<%= subject.getCourseCode() %>" required>
            </div>

            <div class="mb-3">
                <label for="courseTitle" class="form-label">Course Title</label>
                <input type="text" class="form-control" id="courseTitle" name="courseTitle" value="<%= subject.getCourseTitle() %>" required>
            </div>

            <div class="mb-3">
                <label for="deptId" class="form-label">Department ID</label>
                <input type="number" class="form-control" id="deptId" name="deptId" value="<%= subject.getDeptId() %>" required>
            </div>

            <div class="mb-3">
                <label for="batch" class="form-label">Batch</label>
                <input type="text" class="form-control" id="batch" name="batch" value="<%= subject.getBatch() %>" required>
            </div>

            <div class="mb-3">
                <label for="year" class="form-label">Year</label>
                <input type="number" class="form-control" id="year" name="year" value="<%= subject.getYear() %>" required>
            </div>

            <div class="mb-3">
                <label for="semester" class="form-label">Semester</label>
                <input type="number" class="form-control" id="semester" name="semester" value="<%= subject.getSemester() %>" required>
            </div>

            <div class="mb-3">
                <label for="lectureHours" class="form-label">Lecture Hours</label>
                <input type="number" class="form-control" id="lectureHours" name="lectureHours" value="<%= subject.getLectureHours() %>" required>
            </div>

            <div class="mb-3">
                <label for="tutorialHours" class="form-label">Tutorial Hours</label>
                <input type="number" class="form-control" id="tutorialHours" name="tutorialHours" value="<%= subject.getTutorialHours() %>" required>
            </div>

            <div class="mb-3">
                <label for="practicalHours" class="form-label">Practical Hours</label>
                <input type="number" class="form-control" id="practicalHours" name="practicalHours" value="<%= subject.getPracticalHours() %>" required>
            </div>

            <div class="mb-3">
                <label for="credits" class="form-label">Credits</label>
                <input type="number" step="0.1" class="form-control" id="credits" name="credits" value="<%= subject.getCredits() %>" required>
            </div>

            <div class="mb-4"> <%-- Added mb-4 for more space before buttons --%>
                <label for="category" class="form-label">Category</label>
                <input type="text" class="form-control" id="category" name="category" value="<%= subject.getCategory() %>" required>
            </div>

            <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                <button type="submit" class="btn btn-primary me-md-2">Save Changes</button>
                <a href="ViewSubjects" class="btn btn-secondary">Cancel</a>
            </div>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>