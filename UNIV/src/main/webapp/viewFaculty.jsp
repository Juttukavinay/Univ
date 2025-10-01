<%@ page language="java" contentType="text/html; charset=ISO-8859-1"%>
<%@ page import="java.util.List" %>
<%@ page import="model.Faculty, model.Department" %>
<%@ page import="dao.FacultyDAO, dao.DepartmentDAO" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page session="true" %>

<%
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Faculty> facultyList = "Admin".equals(user.getRole())
        ? FacultyDAO.getAllFacultyWithDeptName()
        : FacultyDAO.getFacultyByDeptWithDeptName(user.getDeptId());

    DepartmentDAO departmentDAO = new DepartmentDAO();
    List<Department> departments = departmentDAO.getAllDepartments();

    String facultyJson = new Gson().toJson(facultyList);

    // Retrieve flash messages from session (if any from AddFacultyServlet, EditFacultyServlet, DeleteFacultyServlet)
    String message = (String) session.getAttribute("message");
    String messageType = (String) session.getAttribute("messageType");
    session.removeAttribute("message"); // Remove after displaying
    session.removeAttribute("messageType"); // Remove after displaying
%>

<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Faculty Members</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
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
        /* REMOVED: .theme-toggle CSS as it's no longer a direct element on this page */

        #facultySearch:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 8px rgba(13, 110, 253, 0.3);
            outline: none;
        }
        /* NEW/UPDATED: Styles for the table container and table elements for consistency */
        .table-container {
            background: var(--bs-body-bg);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--bs-border-color);
        }
        .table thead th {
            background: var(--bs-primary);
            color: white;
            font-weight: 600;
            border: none;
            padding: 1rem 0.75rem;
        }
        .table tbody tr:hover {
            background: rgba(13, 110, 253, 0.05);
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

<%-- REMOVED: The <div class="theme-toggle"> and its content have been removed from here --%>

<div class="container py-5">
    <section class="header-section">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-center">
            <div>
                <h1>
                    <i class="fas fa-users-cog me-2"></i> <%-- Changed icon to something more faculty-like --%>
                    <%= user.getRole().equals("Admin") ? "All Faculty Members" : "Faculty Members in Your Department" %>
                </h1>
                <p>Complete list of faculty with department details</p>
            </div>
            <%-- NEW: Display Faculty Count similar to student count --%>
            <div class="mt-3 mt-md-0">
                <div class="badge bg-light text-primary px-3 py-2 fs-6">
                    <i class="fas fa-chalkboard-teacher me-2"></i> <%-- Another faculty-related icon --%>
                    <%= facultyList != null ? facultyList.size() : 0 %> Faculty
                </div>
            </div>
        </div>

        <div class="row mt-3 align-items-center">
            <div class="col-md-6 mb-3">
                <div class="dataTables_filter d-flex align-items-center">
                    <label class="me-2 mb-0"><i class='fas fa-search'></i></label>
                    <input type="search" class="form-control" placeholder="Search faculty..." id="facultySearch" />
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
                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addFacultyModal">
                    <i class="fas fa-user-plus me-2"></i>Add Faculty
                </button>
            </div>
        </div>
    </section>

    <%-- NEW: Display flash messages from session --%>
    <% if (message != null && !message.isEmpty()) { %>
        <div class="alert alert-<%= messageType %> alert-dismissible fade show" role="alert">
            <%= message %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <% } %>

    <div class="table-responsive mt-4 table-container"> <%-- Applied table-container class --%>
        <table id="facultyTable" class="table table-striped table-bordered w-100">
            <thead class="table-primary">
                <tr>
                    <th>Faculty ID</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Role</th>
                    <th>Password</th>
                    <th>Department ID</th>
                    <th>Department Name</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if (facultyList != null && !facultyList.isEmpty()) { %>
                    <% for (Faculty faculty : facultyList) { %>
                        <tr>
                            <td><%= faculty.getFacultyId() %></td>
                            <td><%= faculty.getFacultyName() %></td>
                            <td><%= faculty.getEmail() %></td>
                            <td><%= faculty.getRole() %></td>
                            <td><%= faculty.getPassword() %></td>
                            <td><%= faculty.getDeptId() %></td>
                            <td><%= faculty.getDeptName() != null ? faculty.getDeptName() : "N/A" %></td>
                            <td>
                                <a href="EditFacultyServlet?fid=<%= faculty.getFacultyId() %>" class="btn btn-sm btn-warning me-2 action-btn" title="Edit"> <%-- Added action-btn class --%>
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="DeleteFacultyServlet?fid=<%= faculty.getFacultyId() %>" class="btn btn-sm btn-danger action-btn" title="Delete" <%-- Added action-btn class --%>
                                   onclick="return confirm('Are you sure you want to delete this faculty member?');">
                                    <i class="fas fa-trash-alt"></i>
                                </a>
                            </td>
                        </tr>
                    <% } %>
                <% } else { %>
                    <tr>
                        <td colspan="8"> <%-- Adjusted colspan for 8 columns --%>
                            <div class="no-data-message">
                                <i class="fas fa-chalkboard-teacher"></i>
                                <h5>No faculty members found</h5>
                                <p class="mb-0">Click "Add Faculty" to enroll your first faculty member.</p>
                            </div>
                        </td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="addFacultyModal" tabindex="-1" aria-labelledby="addFacultyModalLabel" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <form action="AddFacultyServlet" method="post">
        <div class="modal-header">
          <h5 class="modal-title" id="addFacultyModalLabel">➕ Add New Faculty</h5> <%-- Added icon --%>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <div class="mb-3">
            <label class="form-label">👤 Name *</label> <%-- Added icon and * --%>
            <input type="text" class="form-control" name="facultyName" placeholder="e.g., Jane Doe" required>
          </div>
          <div class="mb-3">
            <label class="form-label">📧 Email *</label> <%-- Added icon and * --%>
            <input type="email" class="form-control" name="facultyEmail" placeholder="e.g., jane.doe@example.com" required>
          </div>
          <div class="mb-3">
            <label class="form-label">🔒 Password *</label> <%-- Added icon and * --%>
            <input type="password" class="form-control" name="facultyPassword" placeholder="Minimum 6 characters" required>
          </div>
          <div class="mb-3">
            <label class="form-label">💼 Role *</label> <%-- Added icon and * --%>
            <select class="form-select" name="facultyRole" required>
              <option value="">-- Select Role --</option> <%-- Added default option --%>
              <option value="Faculty">Faculty</option>
              <option value="HOD">HOD</option>
            </select>
          </div>
          <% if ("Admin".equals(user.getRole())) { %>
            <div class="mb-3">
              <label class="form-label">🏛️ Department *</label> <%-- Added icon and * --%>
              <select class="form-select" name="deptId" required>
                <option value="">-- Select Department --</option>
                <% for (Department d : departments) { %>
                    <option value="<%= d.getDeptId() %>"><%= d.getDeptName() %></option>
                <% } %>
              </select>
            </div>
          <% } else { %>
            <input type="hidden" name="deptId" value="<%= user.getDeptId() %>">
             <div class="mb-3">
                <label class="form-label">🏛️ Department</label>
                <% Department hodDept = departmentDAO.getDepartmentById(user.getDeptId()); %>
                <input type="text" class="form-control" value="<%= hodDept != null ? hodDept.getDeptName() : "N/A" %>" readonly>
            </div>
          <% } %>
        </div>
        <div class="modal-footer">
          <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
          <button class="btn btn-primary" type="submit">Add Faculty</button>
        </div>
      </form>
    </div>
  </div>
</div>

<input type="file" id="csvFile" accept=".csv" style="display:none" />

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.28/jspdf.plugin.autotable.min.js"></script>

<script>
    const facultyList = <%= facultyJson %>;

    $(document).ready(function () {
        const table = $('#facultyTable').DataTable({
            pageLength: 10,
            lengthChange: false, // Hide the "Show X entries" dropdown
            searching: true,     // Enable built-in search
            ordering: true,      // Enable sorting
            info: false,         // Hide the "Showing X of Y entries" info
            dom: 't<"d-flex justify-content-between align-items-center mt-3"p>', // Just table and pagination
            columnDefs: [{ orderable: false, targets: 7 }] // Disable sorting on 'Actions' column
        });

        // Use DataTables' built-in search
        $('#facultySearch').on('keyup', function () {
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
            alert('CSV upload feature for faculty is coming soon!');
            // You would typically use FormData and fetch API to send the file to a servlet
            // const formData = new FormData();
            // formData.append('csvFile', file);
            // fetch('UploadFacultyCsvServlet', {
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
        // Headers for the sample CSV, matching the Add Faculty modal input fields
        const headers = ['Name', 'Email', 'Password', 'Role', 'Department ID'];
        const csvContent = "data:text/csv;charset=utf-8," + [headers].map(e => e.join(",")).join("\n");
        const link = document.createElement("a");
        link.setAttribute("href", encodeURI(csvContent));
        link.setAttribute("download", "faculty_sample.csv");
        link.click();
    }

    function downloadCSV() {
        const rows = [['Faculty ID', 'Name', 'Email', 'Role', 'Password', 'Department ID', 'Department Name']];
        facultyList.forEach(f => {
            // Be cautious about exporting passwords in plain text in a real application!
            // This is generally not recommended for security reasons.
            rows.push([f.facultyId, f.facultyName, f.email, f.role, f.password, f.deptId, f.deptName || 'N/A']);
        });
        const csvContent = "data:text/csv;charset=utf-8," + rows.map(e => e.join(",")).join("\n");
        const link = document.createElement("a");
        link.setAttribute("href", encodeURI(csvContent));
        link.setAttribute("download", "faculty_list.csv");
        link.click();
    }

    function exportToPDF() {
        const { jsPDF } = window.jspdf;
        const doc = new jsPDF();
        const columns = ['Faculty ID', 'Name', 'Email', 'Role', 'Password', 'Dept ID', 'Dept Name'];
        const rows = facultyList.map(f => [f.facultyId, f.facultyName, f.email, f.role, f.password, f.deptId, f.deptName || 'N/A']);
        doc.autoTable({ head: [columns], body: rows });
        doc.save('faculty_list.pdf');
    }
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>