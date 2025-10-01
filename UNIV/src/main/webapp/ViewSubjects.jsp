<%@ page language="java" contentType="text/html; charset=ISO-8859-1"%>
<%@ page import="model.Subject,java.util.List,model.Faculty" %>
<%@ page import="dao.DepartmentDAO, model.Department" %>
<%@ page import="com.google.gson.Gson" %>

<%
    // Ensure user is logged in
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    // Retrieve subjects list from request attribute (set by a servlet, e.g., ViewSubjectsServlet)
    List<Subject> subjects = (List<Subject>) request.getAttribute("subjects");
    int totalSubjects = (subjects != null) ? subjects.size() : 0;

    // Fetch departments for the modal dropdown if the user is an Admin
    List<Department> departments = null;
    DepartmentDAO departmentDAO = new DepartmentDAO(); // Initialize here for potential HOD department display
    if ("Admin".equals(user.getRole())) {
        departments = departmentDAO.getAllDepartments();
    }

    // Convert subjects list to JSON for JavaScript usage (e.g., export functions)
    String subjectsJson = new Gson().toJson(subjects);

    // Retrieve flash messages from session
    String message = (String) session.getAttribute("message");
    String messageType = (String) session.getAttribute("messageType");
    session.removeAttribute("message"); // Remove after displaying
    session.removeAttribute("messageType"); // Remove after displaying
%>

<!DOCTYPE html>
<html lang="en" data-bs-theme="light"> <%-- data-bs-theme will be set by JS on load --%>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Subject Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />

    <style>
        /* --- Define CSS Variables for Consistency --- */
        :root {
            /* Light Mode Defaults */
            --bs-primary: #0d6efd;
            --bs-primary-rgb: 13, 110, 253;
            --bs-body-bg: #f8f9fa; /* Light background for body */
            --bs-body-color: #212529; /* Dark text for body */
            --bs-border-color: #dee2e6;
            --bs-secondary-color: #6c757d;
            --bs-light: #f8f9fa; /* Standard light color */

            --header-bg: var(--bs-primary);
            --header-text: white;
            --header-shadow: 0 6px 18px rgba(var(--bs-primary-rgb), 0.3);

            --table-bg: #ffffff; /* White background for tables/cards */
            --table-border: var(--bs-border-color);
            --table-header-bg: var(--bs-primary);
            --table-header-text: white;
            --table-row-hover-bg: rgba(var(--bs-primary-rgb), 0.05);

            --form-control-bg: #ffffff;
            --form-control-border: #ced4da;
            --form-control-color: #212529;
            --form-control-placeholder: #6c757d;
            --form-control-focus-shadow: 0 0 8px rgba(var(--bs-primary-rgb), 0.3);

            --modal-content-bg: #ffffff;
            --modal-content-color: #212529;
            --modal-header-border: #dee2e6;
            --modal-footer-border: #dee2e6;

            --alert-success-bg: #d4edda; --alert-success-text: #155724; --alert-success-border: #c3e6cb;
            --alert-danger-bg: #f8d7da; --alert-danger-text: #721c24; --alert-danger-border: #f5c6cb;

            --pagination-button-bg: var(--bs-body-bg);
            --pagination-button-color: var(--bs-body-color);
            --pagination-button-border: var(--bs-border-color);
            --pagination-button-hover-bg: var(--bs-light);
            --pagination-button-current-bg: var(--bs-primary);
            --pagination-button-current-color: #fff;
            --pagination-button-current-border: var(--bs-primary);
            --pagination-button-disabled-color: var(--bs-secondary-color);
            --pagination-button-disabled-bg: var(--bs-body-bg);
            --pagination-button-disabled-border: var(--bs-border-color);

            --transition-speed: 0.3s;
        }

        /* Dark Mode Specific Variables - Overrides defaults when data-bs-theme="dark" */
        html[data-bs-theme="dark"] {
            --bs-body-bg: #212529; /* Dark background for body */
            --bs-body-color: #f8f9fa; /* Light text for body */
            --bs-border-color: #495057;
            --bs-secondary-color: #adb5bd;
            --bs-light: #495057; /* Darker light color for dark mode */

            --header-bg: #2d3748; /* Darker header background */
            --header-text: #f1f5f9;
            --header-shadow: 0 6px 18px rgba(0, 0, 0, 0.4);

            --table-bg: #2d3748; /* Darker background for tables/cards */
            --table-border: #495057;
            --table-header-bg: #1a202c; /* Even darker for table header */
            --table-header-text: #f1f5f9;
            --table-row-hover-bg: rgba(0, 123, 255, 0.15); /* Keep primary blue hover */

            --form-control-bg: #1e293b;
            --form-control-border: #334155;
            --form-control-color: #f1f5f9;
            --form-control-placeholder: #94a3b8;
            --form-control-focus-shadow: 0 0 8px rgba(var(--bs-primary-rgb), 0.4);

            --modal-content-bg: #2d3748;
            --modal-content-color: #f1f5f9;
            --modal-header-border: #495057;
            --modal-footer-border: #495057;

            --alert-success-bg: #28a74520; --alert-success-text: #28a745; --alert-success-border: #28a74550;
            --alert-danger-bg: #dc354520; --alert-danger-text: #dc3545; --alert-danger-border: #dc354550;

            --pagination-button-bg: #2d3748;
            --pagination-button-color: #f8f9fa;
            --pagination-button-border: #495057;
            --pagination-button-hover-bg: #495057;
            --pagination-button-current-bg: var(--bs-primary); /* Keep primary blue */
            --pagination-button-current-color: #fff;
            --pagination-button-current-border: var(--bs-primary);
            --pagination-button-disabled-color: #94a3b8;
            --pagination-button-disabled-bg: #2d3748;
            --pagination-button-disabled-border: #495057;
        }

        body {
            font-family: 'Inter', sans-serif;
            min-height: 100vh;
            background-color: var(--bs-body-bg);
            color: var(--bs-body-color);
            transition: background-color var(--transition-speed), color var(--transition-speed);
        }
        .header-section {
            background: var(--header-bg);
            color: var(--header-text);
            padding: 25px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: var(--header-shadow);
            transition: background-color 0.3s ease, box-shadow 0.3s ease;
        }

        #subjectSearch:focus {
            border-color: var(--bs-primary);
            box-shadow: var(--form-control-focus-shadow);
            outline: none;
        }
        .table-container {
            background: var(--table-bg);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--table-border);
            transition: background-color var(--transition-speed), border-color var(--transition-speed);
        }
        .table thead th {
            background: var(--table-header-bg);
            color: var(--table-header-text);
            font-weight: 600;
            border: none;
            padding: 1rem 0.75rem;
            transition: background-color var(--transition-speed), color var(--transition-speed);
        }
        .table tbody tr {
             color: var(--bs-body-color);
        }
        .table td, .table th {
            border-color: var(--table-border);
        }
        .table tbody tr:hover {
            background: var(--table-row-hover-bg);
        }
        .action-btn {
            width: 32px;
            height: 32px;
            border-radius: 6px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin: 0 2px;
            transition: all 0.2s ease;
            text-decoration: none;
        }
        .action-btn:hover {
            transform: translateY(-2px);
        }
        .no-data-message {
            text-align: center;
            padding: 3rem 1rem;
            color: var(--bs-secondary-color);
        }
        .no-data-message i {
            font-size: 3rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
        .btn-loading {
            position: relative;
            color: transparent !important;
        }
        .btn-loading::after {
            content: '';
            position: absolute;
            width: 16px;
            height: 16px;
            top: 50%;
            left: 50%;
            margin: -8px 0 0 -8px;
            border: 2px solid #fff;
            border-radius: 50%;
            border-top-color: transparent;
            animation: spin 1s linear infinite;
        }
        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* DataTables pagination styling for consistency */
        .dataTables_wrapper .dataTables_paginate .paginate_button {
            padding: 0.5em 0.8em;
            margin-left: 2px;
            border: 1px solid var(--pagination-button-border);
            border-radius: 0.25rem;
            color: var(--pagination-button-color);
            background-color: var(--pagination-button-bg);
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s;
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button.current,
        .dataTables_wrapper .dataTables_paginate .paginate_button.current:hover {
            color: var(--pagination-button-current-color) !important;
            background-color: var(--pagination-button-current-bg);
            border-color: var(--pagination-button-current-border);
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button:hover {
            background-color: var(--pagination-button-hover-bg);
            color: var(--pagination-button-color);
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button.disabled,
        .dataTables_wrapper .dataTables_paginate .paginate_button.disabled:hover {
            color: var(--pagination-button-disabled-color) !important;
            background-color: var(--pagination-button-disabled-bg) !important;
            border-color: var(--pagination-button-disabled-border) !important;
            cursor: default;
        }
        .dataTables_filter label {
            margin-bottom: 0;
            color: var(--bs-body-color);
        }
        .dataTables_filter input {
             background-color: var(--form-control-bg);
             color: var(--form-control-color);
             border-color: var(--form-control-border);
        }
        .dataTables_filter input::placeholder {
             color: var(--form-control-placeholder);
        }

        /* Modal specific styling */
        .modal-content {
            background-color: var(--modal-content-bg);
            color: var(--modal-content-color);
            border: 1px solid var(--table-border);
            transition: background-color var(--transition-speed), color var(--transition-speed), border-color var(--transition-speed);
        }
        .modal-header, .modal-footer {
            border-color: var(--modal-header-border);
        }
        .modal-title {
            color: var(--modal-content-color);
        }
        /* Alerts within content, use standard alert variables */
        .alert {
            border-radius: 0.375rem;
            font-weight: 500;
            text-shadow: none;
            box-shadow: 0 0.125rem 0.25rem rgba(0,0,0,0.075);
            margin-top: 1rem;
            background-color: var(--alert-bg);
            color: var(--alert-text);
            border-color: var(--alert-border);
            transition: background-color var(--transition-speed), color var(--transition-speed), border-color var(--transition-speed);
        }
        .alert-success {
            --alert-bg: var(--alert-success-bg);
            --alert-text: var(--alert-success-text);
            --alert-border: var(--alert-success-border);
        }
        .alert-danger {
            --alert-bg: var(--alert-danger-bg);
            --alert-text: var(--alert-danger-text);
            --alert-border: var(--alert-danger-border);
        }
    </style>
</head>
<body class="bg-light text-dark"> <%-- These classes will be overwritten by JS for dynamic theme, but good as fallback --%>

<jsp:include page="navbar.jsp" /> <%-- Include the consistent navbar here --%>

<div class="container py-5">
    <section class="header-section">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-center">
            <div>
                <h1><i class="fas fa-graduation-cap me-3"></i>Subject Management</h1>
                <p>Manage and view all subjects</p>
            </div>
            <div class="mt-3 mt-md-0">
                <div class="badge bg-light text-primary px-3 py-2 fs-6">
                    <i class="fas fa-book me-2"></i>
                    <span id="totalSubjects"><%= totalSubjects %></span> Subjects
                </div>
            </div>
        </div>

        <div class="row mt-3 align-items-center">
            <div class="col-md-6 mb-3">
                <div class="dataTables_filter d-flex align-items-center">
                    <label class="me-2 mb-0"><i class='fas fa-search'></i></label>
                    <input type="search" class="form-control" placeholder="Search subjects..." id="subjectSearch" />
                </div>
            </div>
            <div class="col-md-6 d-flex justify-content-md-end flex-wrap gap-2">
                <button class="btn btn-warning" onclick="exportToCSV()">
                    <i class="fas fa-file-csv me-2"></i>Export CSV
                </button>
                <button class="btn btn-danger" onclick="exportToPDF()">
                    <i class="fas fa-file-pdf me-2"></i>Export PDF
                </button>
                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addSubjectModal">
                    <i class="fas fa-plus me-2"></i>Add Subject
                </button>
            </div>
        </div>
    </section>

    <%-- Display flash messages from session --%>
    <% if (message != null && !message.isEmpty()) { %>
        <div class="alert alert-<%= messageType %> alert-dismissible fade show" role="alert">
            <%= message %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <% } %>

    <div class="table-responsive mt-4 table-container">
        <table id="subjectTable" class="table table-striped table-bordered w-100">
            <thead class="table-primary">
                <tr>
                    <th>Code</th>
                    <th>Title</th>
                    <th>Batch</th>
                    <th>Year</th>
                    <th>Semester</th>
                    <th>Credits</th>
                    <th>Category</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if (subjects != null && !subjects.isEmpty()) { %>
                    <% for (Subject subject : subjects) { %>
                        <tr>
                            <td><%= subject.getCourseCode() %></td>
                            <td><%= subject.getCourseTitle() %></td>
                            <td><%= subject.getBatch() %></td>
                            <td><%= subject.getYear() %></td>
                            <td><%= subject.getSemester() %></td>
                            <td><%= subject.getCredits() %></td>
                            <td><%= subject.getCategory() %></td>
                            <td>
                                <a href="EditSubjectServlet?subjectId=<%= subject.getSubjectId() %>" class="btn btn-sm btn-warning me-2 action-btn" title="Edit">
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="DeleteSubjectServlet?subjectId=<%= subject.getSubjectId() %>" class="btn btn-sm btn-danger action-btn" title="Delete"
                                   onclick="return confirm('Are you sure you want to delete this subject?');">
                                    <i class="fas fa-trash-alt"></i>
                                </a>
                            </td>
                        </tr>
                    <% } %>
                <% } else { %>
                    <tr>
                        <td colspan="8">
                            <div class="no-data-message">
                                <i class="fas fa-book"></i>
                                <h5>No subjects found</h5>
                                <p class="mb-0">Click "Add Subject" to create your first subject.</p>
                            </div>
                        </td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="addSubjectModal" tabindex="-1" aria-labelledby="addSubjectModalLabel" aria-hidden="true">
  <div class="modal-dialog modal-lg modal-dialog-centered">
    <div class="modal-content">
      <form action="addSubject" method="post">
        <div class="modal-header">
          <h5 class="modal-title" id="addSubjectModalLabel">➕ Add New Subject</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <div class="mb-3">
            <label for="courseCode" class="form-label">📘 Course Code *</label>
            <input type="text" class="form-control" id="courseCode" name="courseCode" placeholder="e.g., CSE101" required>
          </div>

          <div class="mb-3">
            <label for="courseTitle" class="form-label">📖 Course Title *</label>
            <input type="text" class="form-control" id="courseTitle" name="courseTitle" placeholder="e.g., Data Structures" required>
          </div>

          <% if ("Admin".equals(user.getRole())) { %>
            <div class="mb-3">
              <label for="deptId" class="form-label">🏛️ Department *</label>
              <select class="form-select" id="deptId" name="deptId" required>
                <option value="">-- Select Department --</option>
                <% if (departments != null) { %>
                    <% for (Department d : departments) { %>
                        <option value="<%= d.getDeptId() %>"><%= d.getDeptName() %></option>
                    <% } %>
                <% } %>
              </select>
            </div>
          <% } else { %>
            <input type="hidden" name="deptId" value="<%= user.getDeptId() %>">
            <%-- Display the HOD's department name --%>
            <div class="mb-3">
                <label class="form-label">🏛️ Department</label>
                <% Department hodDept = departmentDAO.getDepartmentById(user.getDeptId()); %>
                <input type="text" class="form-control" value="<%= hodDept != null ? hodDept.getDeptName() : "N/A" %>" readonly>
            </div>
          <% } %>

          <div class="row">
            <div class="col-md-6 mb-3">
              <label for="batch" class="form-label">🎓 Batch *</label>
              <input type="text" class="form-control" id="batch" name="batch" placeholder="e.g., 2022-2026" required>
            </div>

            <div class="col-md-3 mb-3">
              <label for="year" class="form-label">📅 Year *</label>
              <select class="form-select" id="year" name="year" required>
                <option value="">Select Year</option>
                <option value="1">1st Year</option>
                <option value="2">2nd Year</option>
                <option value="3">3rd Year</option>
                <option value="4">4th Year</option>
              </select>
            </div>

            <div class="col-md-3 mb-3">
              <label for="semester" class="form-label">🗓️ Semester *</label>
              <select class="form-select" id="semester" name="semester" required>
                <option value="">Select Semester</option>
                <option value="1">1st Semester</option>
                <option value="2">2nd Semester</option>
              </select>
            </div>
          </div>

          <div class="row">
            <div class="col-md-4 mb-3">
              <label for="lectureHours" class="form-label">📚 Lecture Hours *</label>
              <input type="number" class="form-control" id="lectureHours" name="lectureHours" min="0" required>
            </div>
            <div class="col-md-4 mb-3">
              <label for="tutorialHours" class="form-label">✏️ Tutorial Hours *</label>
              <input type="number" class="form-control" id="tutorialHours" name="tutorialHours" min="0" required>
            </div>
            <div class="col-md-4 mb-3">
              <label for="practicalHours" class="form-label">🧪 Practical Hours *</label>
              <input type="number" class="form-control" id="practicalHours" name="practicalHours" min="0" required>
            </div>
          </div>

          <div class="mb-3">
            <label for="credits" class="form-label">🏆 Credits *</label>
            <input type="number" step="0.1" class="form-control" id="credits" name="credits" min="0" required>
          </div>

          <div class="mb-3">
            <label for="category" class="form-label">📂 Category *</label>
            <select name="category" class="form-select" id="category" required>
                <option value="">Select Category</option>
                <option value="Core">Core</option>
                <option value="Elective">Elective</option>
                <option value="Lab">Lab</option>
                <option value="Project">Project</option>
                <option value="Seminar">Seminar</option>
            </select>
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
          <button class="btn btn-primary" type="submit">Add Subject</button>
        </div>
      </form>
    </div>
  </div>
</div>


<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.28/jspdf.plugin.autotable.min.js"></script>

<script>
    const subjectsList = <%= subjectsJson %>; // Pass Java list to JavaScript

    $(document).ready(function () {
        const table = $('#subjectTable').DataTable({
            pageLength: 10,
            lengthChange: false,
            dom: 't<"d-flex justify-content-between align-items-center mt-3"p>', // Paging at bottom, info hidden
            columnDefs: [{ orderable: false, targets: 7 }], // Disable sorting on 'Actions' column
            order: [[1, 'asc']] // Default sort by Title
        });

        $('#subjectSearch').on('keyup', function () {
            table.search(this.value).draw();
        });

        // Apply theme on page load for consistency
        const savedTheme = localStorage.getItem('theme') || 'light';
        document.documentElement.setAttribute('data-bs-theme', savedTheme);
        // The body classes bg-light/text-dark are now handled by Bootstrap's data-bs-theme and our CSS variables
        // document.body.className = savedTheme === 'dark' ? 'bg-dark text-light' : 'bg-light text-dark'; // This line can be removed as CSS variables handle it.

        // NO MORE JAVASCRIPT DIRECT STYLE MANIPULATION FOR THEME, CSS HANDLES IT!
    });

    function exportToCSV() {
        const button = event.target.closest('button');
        button.classList.add('btn-loading');

        const rows = [['Course Code', 'Course Title', 'Batch', 'Year', 'Semester', 'Credits', 'Category']];
        subjectsList.forEach(s => {
            rows.push([s.courseCode, s.courseTitle, s.batch, s.year, s.semester, s.credits, s.category]);
        });
        const blob = new Blob([rows.map(e => e.join(",")).join("\n")], { type: "text/csv;charset=utf-utf-8;" });
        const link = document.createElement("a");
        link.href = URL.createObjectURL(blob);
        link.download = "subjects_list.csv";
        link.click();

        setTimeout(() => {
            button.classList.remove('btn-loading');
        }, 1000);
    }

    function exportToPDF() {
        const { jsPDF } = window.jspdf;
        const doc = new jsPDF();
        const columns = ['Code', 'Title', 'Batch', 'Year', 'Semester', 'Credits', 'Category'];
        const rows = subjectsList.map(s => [s.courseCode, s.courseTitle, s.batch, s.year, s.semester, s.credits, s.category]);
        doc.autoTable({ head: [columns], body: rows });
        doc.save('subjects_list.pdf');
    }
</script>
</body>
<jsp:include page="/footer.jsp"/>
</html>