<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="java.io.*, java.sql.*, java.util.*" %>
<%@ page import="org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%@ page import="org.apache.commons.io.output.*" %>
<%@ page import="model.Faculty" %> <%-- Import Faculty model for user role check --%>

<%
    // Ensure user is logged in and is Admin
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null || (!"Admin".equals(user.getRole()))) { // Only Admin can access this upload page
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String studentError = null;
    String facultyError = null;
    String subjectError = null;

    boolean studentSuccess = false;
    boolean facultySuccess = false;
    boolean subjectSuccess = false;

    // Database connection details (consider moving these to a utility class or context listener)
    String dbURL = "jdbc:mysql://localhost:3306/university-db";
    String dbUser = "jntugv-attendance";
    String dbPass = "Jntugv@Attendance_24";

    // Initialize session messages (clear previous ones if any)
    String message = null;
    String messageType = null;

    // Check for previous messages (after redirect from self-submission)
    // This part is for messages set during the POST request handled on this page.
    if (request.getMethod().equalsIgnoreCase("POST")) {
        if (ServletFileUpload.isMultipartContent(request)) {
            DiskFileItemFactory factory = new DiskFileItemFactory();
            // Set size thresholds and repository location for temporary files
            factory.setSizeThreshold(1024 * 1024 * 5); // 5 MB
            factory.setRepository(new File(System.getProperty("java.io.tmpdir"))); // Use system temp directory

            ServletFileUpload upload = new ServletFileUpload(factory);
            upload.setSizeMax(1024 * 1024 * 50); // Max 50 MB total upload size

            try {
                List<FileItem> items = upload.parseRequest(request);
                for (FileItem item : items) {
                    if (!item.isFormField()) { // Process only file upload fields
                        InputStream input = item.getInputStream();
                        BufferedReader reader = new BufferedReader(new InputStreamReader(input));
                        String line;
                        boolean firstLine = true; // To skip header row

                        String currentFileType = "";
                        if (item.getFieldName().equals("studentCsv")) currentFileType = "Student";
                        else if (item.getFieldName().equals("facultyCsv")) currentFileType = "Faculty";
                        else if (item.getFieldName().equals("subjectCsv")) currentFileType = "Subject";

                        // Use try-with-resources for Connection, PreparedStatement, and Reader
                        try (Connection conn = DriverManager.getConnection(dbURL, dbUser, dbPass)) {
                            Class.forName("com.mysql.cj.jdbc.Driver"); // Load driver once

                            if (item.getFieldName().equals("studentCsv")) {
                                PreparedStatement stmt = conn.prepareStatement("INSERT INTO students (roll_no, student_name, dept_id, batch, year, semester, email) VALUES (?, ?, ?, ?, ?, ?, ?)");
                                int rowsInserted = 0;
                                while ((line = reader.readLine()) != null) {
                                    if (firstLine) { firstLine = false; continue; }
                                    if (line.trim().isEmpty()) continue; // Skip empty lines
                                    String[] parts = line.split(",", -1); // -1 to keep trailing empty strings
                                    if (parts.length < 7) {
                                        System.err.println("Skipping malformed student row: " + line);
                                        continue;
                                    }
                                    stmt.setString(1, parts[0].trim());
                                    stmt.setString(2, parts[1].trim());
                                    stmt.setInt(3, Integer.parseInt(parts[2].trim()));
                                    stmt.setString(4, parts[3].trim());
                                    stmt.setInt(5, Integer.parseInt(parts[4].trim()));
                                    stmt.setInt(6, Integer.parseInt(parts[5].trim()));
                                    stmt.setString(7, parts[6].trim()); // Email can be empty
                                    stmt.addBatch(); // Add to batch for efficiency
                                }
                                int[] results = stmt.executeBatch(); // Execute all inserts
                                for (int result : results) {
                                    if (result > 0) rowsInserted++;
                                }
                                studentSuccess = (rowsInserted > 0);
                                if (studentSuccess) {
                                    message = rowsInserted + " student records uploaded successfully!";
                                    messageType = "success";
                                } else {
                                    message = "No student records uploaded. Check CSV format or data.";
                                    messageType = "warning";
                                }
                                break; // Only one file processed per form submission
                            } else if (item.getFieldName().equals("facultyCsv")) {
                                PreparedStatement stmt = conn.prepareStatement("INSERT INTO faculty (faculty_name, dept_id, email, password, role) VALUES (?, ?, ?, ?, ?)");
                                int rowsInserted = 0;
                                while ((line = reader.readLine()) != null) {
                                    if (firstLine) { firstLine = false; continue; }
                                    if (line.trim().isEmpty()) continue;
                                    String[] parts = line.split(",", -1);
                                    if (parts.length < 5) {
                                        System.err.println("Skipping malformed faculty row: " + line);
                                        continue;
                                    }
                                    stmt.setString(1, parts[0].trim());
                                    stmt.setInt(2, Integer.parseInt(parts[1].trim()));
                                    stmt.setString(3, parts[2].trim());
                                    stmt.setString(4, parts[3].trim()); // Password
                                    stmt.setString(5, parts[4].trim());
                                    stmt.addBatch();
                                }
                                int[] results = stmt.executeBatch();
                                for (int result : results) {
                                    if (result > 0) rowsInserted++;
                                }
                                facultySuccess = (rowsInserted > 0);
                                if (facultySuccess) {
                                    message = rowsInserted + " faculty records uploaded successfully!";
                                    messageType = "success";
                                } else {
                                    message = "No faculty records uploaded. Check CSV format or data.";
                                    messageType = "warning";
                                }
                                break;
                            } else if (item.getFieldName().equals("subjectCsv")) {
                                PreparedStatement stmt = conn.prepareStatement("INSERT INTO subjects (course_code, course_title, dept_id, batch, year, semester, lecture_hours, tutorial_hours, practical_hours, credits, category) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
                                int rowsInserted = 0;
                                while ((line = reader.readLine()) != null) {
                                    if (firstLine) { firstLine = false; continue; }
                                    if (line.trim().isEmpty()) continue;
                                    String[] parts = line.split(",", -1);
                                    if (parts.length < 11) { // Now expecting 11 parts for category
                                        System.err.println("Skipping malformed subject row: " + line);
                                        continue;
                                    }
                                    stmt.setString(1, parts[0].trim());
                                    stmt.setString(2, parts[1].trim());
                                    stmt.setInt(3, Integer.parseInt(parts[2].trim()));
                                    stmt.setString(4, parts[3].trim());
                                    stmt.setInt(5, Integer.parseInt(parts[4].trim()));
                                    stmt.setInt(6, Integer.parseInt(parts[5].trim()));
                                    stmt.setInt(7, Integer.parseInt(parts[6].trim()));
                                    stmt.setInt(8, Integer.parseInt(parts[7].trim()));
                                    stmt.setInt(9, Integer.parseInt(parts[8].trim()));
                                    stmt.setBigDecimal(10, new java.math.BigDecimal(parts[9].trim()));
                                    stmt.setString(11, parts[10].trim()); // New category field
                                    stmt.addBatch();
                                }
                                int[] results = stmt.executeBatch();
                                for (int result : results) {
                                    if (result > 0) rowsInserted++;
                                }
                                subjectSuccess = (rowsInserted > 0);
                                if (subjectSuccess) {
                                    message = rowsInserted + " subject records uploaded successfully!";
                                    messageType = "success";
                                } else {
                                    message = "No subject records uploaded. Check CSV format or data.";
                                    messageType = "warning";
                                }
                                break;
                            }
                        } catch (SQLException e) {
                            message = "Database Error during " + currentFileType + " upload: " + e.getMessage();
                            messageType = "danger";
                            System.err.println("SQL Error during " + currentFileType + " upload: " + e.getMessage());
                            e.printStackTrace();
                        } catch (NumberFormatException e) {
                             message = "Data Format Error in " + currentFileType + " CSV. Check numeric fields: " + e.getMessage();
                             messageType = "danger";
                             System.err.println("Number format error in " + currentFileType + " CSV: " + e.getMessage());
                             e.printStackTrace();
                        } catch (Exception e) {
                            message = "An unexpected error occurred during " + currentFileType + " upload: " + e.getMessage();
                            messageType = "danger";
                            System.err.println("General error during " + currentFileType + " upload: " + e.getMessage());
                            e.printStackTrace();
                        } finally {
                            reader.close();
                        }
                    }
                }
            } catch (FileUploadException e) {
                message = "File Upload Error: " + e.getMessage() + ". File might be too large or not in multipart format.";
                messageType = "danger";
                System.err.println("FileUploadException: " + e.getMessage());
                e.printStackTrace();
            } catch (Exception e) {
                message = "An unexpected error occurred during file processing: " + e.getMessage();
                messageType = "danger";
                System.err.println("General file processing error: " + e.getMessage());
                e.printStackTrace();
            }
        }
    }

    // Set messages to session for redirection or display on current page
    if (message != null) {
        session.setAttribute("message", message);
        session.setAttribute("messageType", messageType);
    }
    // Redirect after setting session attributes if a file was successfully processed
    // This is crucial to prevent "form resubmission" on refresh and to show message after redirect.
    if (request.getMethod().equalsIgnoreCase("POST") && (studentSuccess || facultySuccess || subjectSuccess || message != null)) {
         if (studentSuccess) {
            response.sendRedirect("AllStudents.jsp"); // Redirect to the students list page
        } else if (facultySuccess) {
            response.sendRedirect("viewFaculty.jsp"); // Redirect to the faculty list page
        } else if (subjectSuccess) {
            response.sendRedirect("ViewSubjects.jsp"); // Redirect to the subjects list page
        } else {
            response.sendRedirect("upload.jsp"); // Redirect back to self to show error message
        }
        return;
    }

    // Retrieve and clear flash messages for display on GET request
    String flashMessage = (String) session.getAttribute("message");
    String flashMessageType = (String) session.getAttribute("messageType");
    session.removeAttribute("message");
    session.removeAttribute("messageType");
%>

<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bulk Data Upload</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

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
        .upload-card {
            background: var(--bs-body-bg);
            border-radius: 12px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--bs-border-color);
            padding: 2rem;
            margin-bottom: 2rem;
        }
        .upload-card h3 {
            color: var(--bs-primary);
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .upload-card .form-control[type="file"] {
            border: 1px solid var(--bs-border-color);
            padding: 0.75rem 1rem;
            border-radius: 0.5rem;
        }
        .upload-card .form-control[type="file"]:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 8px rgba(13, 110, 253, 0.3);
            outline: none;
        }
        .upload-card .btn {
            margin-top: 1rem;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
        }
        .alert {
            margin-top: 1rem;
            border-radius: 0.5rem;
        }
        .sample-csv-link {
            font-size: 0.9em;
            margin-top: 0.5rem;
            display: inline-block;
        }
        .btn-loading {
            position: relative;
            color: transparent !important; /* Hide text */
            pointer-events: none; /* Disable clicks during loading */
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
    </style>
</head>
<body class="bg-light text-dark">

<jsp:include page="navbar.jsp" />

<div class="container py-5">
    <section class="header-section">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-center">
            <div>
                <h1><i class="fas fa-file-upload me-3"></i>Bulk Data Upload</h1>
                <p>Effortlessly upload student, faculty, and subject data using CSV files.</p>
            </div>
            <div class="mt-3 mt-md-0">
                <div class="badge bg-light text-primary px-3 py-2 fs-6">
                    <i class="fas fa-cloud-upload-alt me-2"></i> Streamlined Import
                </div>
            </div>
        </div>
    </section>

    <%-- Display flash messages from session --%>
    <% if (flashMessage != null && !flashMessage.isEmpty()) { %>
        <div class="alert alert-<%= flashMessageType %> alert-dismissible fade show" role="alert">
            <%= flashMessage %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    <% } %>

    <div class="row">
        <div class="col-md-4">
            <div class="upload-card">
                <h3><i class="fas fa-user-graduate"></i> Students</h3>
                <p class="text-muted">Upload a CSV file containing student records.</p>
                <form method="post" enctype="multipart/form-data" id="studentUploadForm">
                    <input type="file" name="studentCsv" accept=".csv" class="form-control" required>
                    <button type="submit" class="btn btn-success mt-3 w-100"><i class="fas fa-upload"></i> Upload Students</button>
                    <a href="#" onclick="downloadSampleCSV('student')" class="sample-csv-link"><i class="fas fa-file-csv me-1"></i> Download Sample CSV</a>
                </form>
            </div>
        </div>

        <div class="col-md-4">
            <div class="upload-card">
                <h3><i class="fas fa-chalkboard-teacher"></i> Faculty</h3>
                <p class="text-muted">Upload a CSV file containing faculty records.</p>
                <form method="post" enctype="multipart/form-data" id="facultyUploadForm">
                    <input type="file" name="facultyCsv" accept=".csv" class="form-control" required>
                    <button type="submit" class="btn btn-primary mt-3 w-100"><i class="fas fa-upload"></i> Upload Faculty</button>
                    <a href="#" onclick="downloadSampleCSV('faculty')" class="sample-csv-link"><i class="fas fa-file-csv me-1"></i> Download Sample CSV</a>
                </form>
            </div>
        </div>

        <div class="col-md-4">
            <div class="upload-card">
                <h3><i class="fas fa-book"></i> Subjects</h3>
                <p class="text-muted">Upload a CSV file containing subject details.</p>
                <form method="post" enctype="multipart/form-data" id="subjectUploadForm">
                    <input type="file" name="subjectCsv" accept=".csv" class="form-control" required>
                    <button type="submit" class="btn btn-warning mt-3 w-100"><i class="fas fa-upload"></i> Upload Subjects</button>
                    <a href="#" onclick="downloadSampleCSV('subject')" class="sample-csv-link"><i class="fas fa-file-csv me-1"></i> Download Sample CSV</a>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>

<script>
    $(document).ready(function() {
        // Theme application logic (consistent with other pages)
        const savedTheme = localStorage.getItem('theme') || 'light';
        document.documentElement.setAttribute('data-bs-theme', savedTheme);
        document.body.className = savedTheme === 'dark' ? 'bg-dark text-light' : 'bg-light text-dark';

        // Conditional styling for dark mode, if the savedTheme is dark.
        if (savedTheme === 'dark') {
            $('.upload-card, .form-control').each(function() {
                $(this).css({
                    'background-color': '#1e293b',
                    'color': '#f1f5f9',
                    'border-color': '#334155'
                });
            });
            $('.upload-card h3').css('color', '#f1f5f9'); // Adjust heading color
            $('.text-muted').css('color', '#a1a1aa !important'); // Adjust muted text color
        }

        // Add loading spinner to buttons on form submission
        $('form').on('submit', function() {
            $(this).find('button[type="submit"]').addClass('btn-loading');
        });
    });

    function downloadSampleCSV(type) {
        let headers;
        let filename;
        switch (type) {
            case 'student':
                headers = ['roll_no', 'student_name', 'dept_id', 'batch', 'year', 'semester', 'email'];
                filename = 'sample_students.csv';
                break;
            case 'faculty':
                headers = ['faculty_name', 'dept_id', 'email', 'password', 'role'];
                filename = 'sample_faculty.csv';
                break;
            case 'subject':
                // Updated headers for subjects based on the new 11 parts
                headers = ['course_code', 'course_title', 'dept_id', 'batch', 'year', 'semester', 'lecture_hours', 'tutorial_hours', 'practical_hours', 'credits', 'category'];
                filename = 'sample_subjects.csv';
                break;
            default:
                console.error('Unknown sample CSV type:', type);
                return;
        }

        const csvContent = "data:text/csv;charset=utf-8," + headers.join(",");
        const link = document.createElement("a");
        link.setAttribute("href", encodeURI(csvContent));
        link.setAttribute("download", filename);
        document.body.appendChild(link); // Required for Firefox
        link.click();
        document.body.removeChild(link); // Clean up
    }
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>