<%@ page language="java" contentType="text/html; charset=ISO-8859-1"%>
<%@ page import="java.util.List" %>
<%@ page import="model.Student" %>
<%@ page import="dao.StudentDAO" %>
<%@ page import="dao.DepartmentDAO" %>
<%@ page import="model.Department" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="model.Faculty" %>

<%
    // Ensure user is logged in and has appropriate role
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null || (!"Admin".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Fetch students based on user role
    List<Student> studentList = null;
    DepartmentDAO deptDao = new DepartmentDAO();
    List<Department> departments = deptDao.getAllDepartments();

    if ("Admin".equals(user.getRole())) {
        studentList = StudentDAO.getAllStudentsWithDeptName();
    } else if ("HOD".equals(user.getRole())) {
        studentList = StudentDAO.getStudentsByDeptIdWithDeptName(user.getDeptId());
    }

    // Convert student list to JSON for JavaScript usage (DataTables, exports)
    String studentJson = new Gson().toJson(studentList);

    // Retrieve flash messages from session (if any from AddStudentServlet, EditStudentServlet, DeleteStudentServlet)
    String message = (String) session.getAttribute("message");
    String messageType = (String) session.getAttribute("messageType");
    session.removeAttribute("message"); // Remove after displaying
    session.removeAttribute("messageType"); // Remove after displaying
%>

<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />

    <style>
        body {
            font-family: 'Inter', sans-serif;
            min-height: 100vh;
            transition: background-color 0.3s, color 0.3s;
        }
        .header-section {
            background: var(--bs-primary);
            color: white;
            padding: 25px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 6px 18px rgba(13, 110, 253, 0.3);
        }
        /* The .theme-toggle CSS and its child styles have been removed */

        #studentSearch:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 8px rgba(13, 110, 253, 0.3);
            outline: none;
        }
        .table-container {
            background: var(--bs-body-bg); /* Use Bootstrap variable for background */
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--bs-border-color); /* Use Bootstrap variable for border */
        }
        .table thead th {
            background: var(--bs-primary);
            color: white;
            font-weight: 600;
            border: none;
            padding: 1rem 0.75rem;
        }
        .table tbody tr:hover {
            background: rgba(13, 110, 253, 0.05); /* Light hover for primary theme */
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
        /* DataTables pagination styling for consistency */
        .dataTables_wrapper .dataTables_paginate .paginate_button {
            padding: 0.5em 0.8em;
            margin-left: 2px;
            border: 1px solid var(--bs-border-color);
            border-radius: 0.25rem;
            color: var(--bs-body-color);
            background-color: var(--bs-body-bg);
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s;
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button.current,
        .dataTables_wrapper .dataTables_paginate .paginate_button.current:hover {
            color: #fff !important;
            background-color: var(--bs-primary);
            border-color: var(--bs-primary);
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button:hover {
            background-color: var(--bs-light);
            color: var(--bs-body-color);
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button.disabled,
        .dataTables_wrapper .dataTables_paginate .paginate_button.disabled:hover {
            color: var(--bs-secondary-color) !important;
            background-color: var(--bs-body-bg) !important;
            border-color: var(--bs-border-color) !important;
            cursor: default;
        }
        .dataTables_filter label {
            margin-bottom: 0; /* Align search label with input */
        }
    </style>
</head>
<body class="bg-light text-dark">

<jsp:include page="navbar.jsp" />

<%-- The <div class="theme-toggle"> and its content have been removed from here --%>

<div class="container py-5">
    <section class="header-section">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-center">
            <div>
                <h1>
                    <i class="fas fa-user-graduate me-2"></i>
                    <%= user.getRole().equals("Admin") ? "All Students" : "Students in Your Department" %>
                </h1>
                <p>Complete list of students with department details</p>
            </div>
            <div class="mt-3 mt-md-0">
                <div class="badge bg-light text-primary px-3 py-2 fs-6">
                    <i class="fas fa-users me-2"></i>
                    <%= studentList != null ? studentList.size() : 0 %> Students
                </div>
            </div>
        </div>

        <div class="row mt-3 align-items-center">
            <div class="col-md-6 mb-3">
                <div class="dataTables_filter d-flex align-items-center">
                    <label class="me-2 mb-0"><i class='fas fa-search'></i></label>
                    <input type="search" class="form-control" placeholder="Search students..." id="studentSearch" />
                </div>
            </div>
            <div class="col-md-6 d-flex justify-content-md-end flex-wrap gap-2">
             
                <button class="btn btn-info" onclick="downloadSampleCSV()">
                    <i class="fas fa-file-csv me-2"></i>Sample CSV
                </button>
                <button class="btn btn-warning" onclick="downloadCSV()">
                    <i class="fas fa-download me-2"></i>Export CSV
                </button>
                <button class="btn btn-danger" onclick="exportToPDF()">
                    <i class="fas fa-file-pdf me-2"></i>Export PDF
                </button>
                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addStudentModal">
                    <i class="fas fa-user-plus me-2"></i>Add Student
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
        <table id="studentTable" class="table table-striped table-bordered w-100">
            <thead class="table-primary">
                <tr>
                    <th>Student ID</th>
                    <th>Roll No</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Department</th>
                    <th>Batch</th>
                    <th>Year</th>
                    <th>Semester</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if (studentList != null && !studentList.isEmpty()) { %>
                    <% for (Student s : studentList) { %>
                        <tr>
                            <td><%= s.getStudentId() %></td>
                            <td><%= s.getRollNo() %></td>
                            <td><%= s.getStudentName() %></td>
                            <td><%= s.getEmail() %></td>
                            <td><%= s.getDeptName() != null ? s.getDeptName() : "N/A" %></td>
                            <td><%= s.getBatch() %></td>
                            <td><%= s.getYear() %></td>
                            <td><%= s.getSemester() %></td>
                            <td>
                                <a href="EditStudentServlet?sid=<%= s.getStudentId() %>" class="btn btn-sm btn-warning me-2 action-btn" title="Edit">
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="DeleteStudentServlet?sid=<%= s.getStudentId() %>" class="btn btn-sm btn-danger action-btn" title="Delete"
                                   onclick="return confirm('Are you sure you want to delete this student?');">
                                    <i class="fas fa-trash-alt"></i>
                                </a>
                            </td>
                        </tr>
                    <% } %>
                <% } else { %>
                    <tr>
                        <td colspan="9">
                            <div class="no-data-message">
                                <i class="fas fa-user-graduate"></i>
                                <h5>No students found</h5>
                                <p class="mb-0">Click "Add Student" to enroll your first student.</p>
                            </div>
                        </td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="addStudentModal" tabindex="-1" aria-labelledby="addStudentModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <form action="AddStudentServlet" method="post">
                <div class="modal-header">
                    <h5 class="modal-title" id="addStudentModalLabel">➕ Add New Student</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label for="rollNo" class="form-label">📝 Roll No *</label>
                        <input type="text" class="form-control" id="rollNo" name="rollNo" placeholder="e.g., 2022001" required>
                    </div>
                    <div class="mb-3">
                        <label for="studentName" class="form-label">👤 Name *</label>
                        <input type="text" class="form-control" id="studentName" name="studentName" placeholder="e.g., John Doe" required>
                    </div>
                    <div class="mb-3">
                        <label for="email" class="form-label">📧 Email</label>
                        <input type="email" class="form-control" id="email" name="email" placeholder="e.g., john.doe@example.com">
                    </div>
                    <%-- Department selection based on user role --%>
                    <% if ("Admin".equals(user.getRole())) { %>
                        <div class="mb-3">
                            <label for="deptId" class="form-label">🏛️ Department *</label>
                            <select class="form-select" id="deptId" name="deptId" required>
                                <option value="">-- Select Department --</option>
                                <% for (Department dept : departments) { %>
                                    <option value="<%= dept.getDeptId() %>"><%= dept.getDeptName() %></option>
                                <% } %>
                            </select>
                        </div>
                    <% } else { %>
                        <%-- HOD's department is pre-selected and hidden --%>
                        <input type="hidden" name="deptId" value="<%= user.getDeptId() %>">
                        <div class="mb-3">
                            <label class="form-label">🏛️ Department</label>
                            <%-- Retrieve department name using deptDao for display --%>
                            <% Department hodDept = deptDao.getDepartmentById(user.getDeptId()); %>
                            <input type="text" class="form-control" value="<%= hodDept != null ? hodDept.getDeptName() : "N/A" %>" readonly>
                        </div>
                    <% } %>
                    <div class="mb-3">
                        <label for="batch" class="form-label">🎓 Batch *</label>
                        <input type="text" class="form-control" id="batch" name="batch" placeholder="e.g., 2022-2026" required>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="year" class="form-label">📅 Year *</label>
                            <select class="form-select" id="year" name="year" required>
                                <option value="">Select Year</option>
                                <option value="1">1st Year</option>
                                <option value="2">2nd Year</option>
                                <option value="3">3rd Year</option>
                                <option value="4">4th Year</option>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="semester" class="form-label">🗓️ Semester *</label>
                            <select class="form-select" id="semester" name="semester" required>
                                <option value="">Select Semester</option>
                                <option value="1">1st Semester</option>
                                <option value="2">2nd Semester</option>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button class="btn btn-primary" type="submit">Add Student</button>
                </div>
            </form>
        </div>
    </div>
</div>

<input type="file" id="csvFile" accept=".csv" style="display: none;" />

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.28/jspdf.plugin.autotable.min.js"></script>

<script>
    const studentList = <%= studentJson %>;

    $(document).ready(function () {
        const table = $('#studentTable').DataTable({
            pageLength: 10,
            lengthChange: false, // Hide the "Show X entries" dropdown
            searching: true,     // Enable built-in search
            ordering: true,      // Enable sorting
            info: false,         // Hide the "Showing X of Y entries" info
            dom: 't<"d-flex justify-content-between align-items-center mt-3"p>', // Just table and pagination
            columnDefs: [{ orderable: false, targets: 8 }] // Disable sorting on 'Actions' column
        });

        // Use DataTables' built-in search
        $('#studentSearch').on('keyup', function () {
            table.search(this.value).draw();
        });

        // The theme toggle JavaScript functionality has been completely removed from here.

        // This ensures the theme remains consistent even without the toggle button on this page.
        // It relies on a "master" theme setting from another page or a default.
        const savedTheme = localStorage.getItem('theme') || 'light';
        // Applying the theme on load, even without a toggle button, for consistency
        // This keeps the page respecting the last saved theme from localStorage
        document.documentElement.setAttribute('data-bs-theme', savedTheme);
        document.body.className = savedTheme === 'dark' ? 'bg-dark text-light' : 'bg-light text-dark';

        // Conditional styling for dark mode, if the savedTheme is dark.
        // This is important to ensure elements like modals and tables adapt.
        if (savedTheme === 'dark') {
            $('.modal-content, .form-control, .form-select').each(function() {
                $(this).css({
                    'background-color': '#1e293b',
                    'color': '#f1f5f9',
                    'border-color': '#334155'
                });
            });
            $('.table').css({'background-color': '#1e293b'});
            $('.dataTables_wrapper .pagination .paginate_button').css({
                'background-color': '#1e293b',
                'color': '#f1f5f9',
                'border-color': '#334155'
            });
            $('.dataTables_wrapper .pagination .paginate_button.current').css({
                'background-color': '#0d6efd',
                'border-color': '#0d6efd',
                'color': 'white'
            });
            $('.table thead th').css({
                'background': '#0d6efd',
                'color': 'white'
            });
        }
    });

    function triggerCSVUpload() {
        document.getElementById('csvFile').click();
    }

    document.getElementById('csvFile').addEventListener('change', function (e) {
        const file = e.target.files[0];
        if (file && file.name.endsWith('.csv')) {
            alert('CSV upload feature for students is coming soon!');
            // You would typically use FormData and fetch API to send the file to a servlet
            // const formData = new FormData();
            // formData.append('csvFile', file);
            // fetch('UploadStudentsCsvServlet', {
            //     method: 'POST',
            //     body: formData
            // })
            // .then(response => response.json())
            // .then(data => {
            //     if(data.success) { alert('Upload successful!'); location.reload(); }
            //     else { alert('Upload failed: ' + data.message); }
            // })
            // .catch(error => console.error('Error:', error));
        } else {
            alert('Please select a valid CSV file.');
        }
    });

    function downloadSampleCSV() {
        // Headers for the sample CSV, matching the Add Student modal input fields
        const headers = ['Roll No', 'Name', 'Email', 'Department ID', 'Batch', 'Year', 'Semester'];
        const csvContent = "data:text/csv;charset=utf-8," + [headers].map(e => e.join(",")).join("\n");
        const link = document.createElement("a");
        link.setAttribute("href", encodeURI(csvContent));
        link.setAttribute("download", "students_sample.csv");
        link.click();
    }

    function downloadCSV() {
        const rows = [['Student ID', 'Roll No', 'Name', 'Email', 'Department Name', 'Batch', 'Year', 'Semester']];
        studentList.forEach(s => {
            rows.push([s.studentId, s.rollNo, s.studentName, s.email, s.deptName || 'N/A', s.batch, s.year, s.semester]);
        });
        const csvContent = "data:text/csv;charset=utf-8," + rows.map(e => e.join(",")).join("\n");
        const link = document.createElement("a");
        link.setAttribute("href", encodeURI(csvContent));
        link.setAttribute("download", "students_list.csv");
        link.click();
    }

    function exportToPDF() {
        const { jsPDF } = window.jspdf;
        const doc = new jsPDF();
        const columns = ['Student ID', 'Roll No', 'Name', 'Email', 'Dept Name', 'Batch', 'Year', 'Sem'];
        const rows = studentList.map(s => [s.studentId, s.rollNo, s.studentName, s.email, s.deptName || 'N/A', s.batch, s.year, s.semester]);
        doc.autoTable({ head: [columns], body: rows });
        doc.save('students_list.pdf');
    }
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>