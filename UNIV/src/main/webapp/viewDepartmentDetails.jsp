<%@ page import="java.util.*, model.Faculty, model.Department" %>
<!DOCTYPE html>
<html>
<head>
    <title>Department Details</title>
    <!-- Bootstrap 5.3 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">

    <style>
        body {
            background-color: #f8f9fa;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .faculty-card {
            transition: transform 0.2s ease;
        }
        .faculty-card:hover {
            transform: scale(1.02);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
        #searchFaculty {
            max-width: 400px;
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container py-5">
    <%
        Department dept = (Department) request.getAttribute("department");
        List<Faculty> facultyList = (List<Faculty>) request.getAttribute("facultyList");
        Faculty hod = (Faculty) request.getAttribute("hod");
    %>

    <!-- HOD Section -->
    <div class="mb-4">
        <h4 class="fw-bold text-primary d-flex align-items-center gap-3">
            <i class="bi bi-person-badge me-2"></i>
            Head of Department:
            <%
                if (hod != null) {
            %>
                <span><%= hod.getFacultyName() %></span>

                <!-- Edit HOD form -->
                <form action="AssignHodServlet" method="post" class="d-flex align-items-center gap-2">
                    <input type="hidden" name="deptId" value="<%= dept.getDeptId() %>"/>
                    <select name="facultyId" id="facultySelect" class="form-select form-select-sm w-auto" required>
                        <option disabled selected>Select new HOD</option>
                        <%
                            for (Faculty f : facultyList) {
                                if (hod.getFacultyId() != f.getFacultyId()) {
                        %>
                            <option value="<%= f.getFacultyId() %>"><%= f.getFacultyName() %></option>
                        <%
                                }
                            }
                        %>
                    </select>
                    <button type="submit" id="changeBtn" class="btn btn-sm btn-warning" disabled>
                        <i class="bi bi-pencil"></i> Change HOD
                    </button>
                </form>
            <%
                } else {
            %>
                <span class="text-danger">No HOD Assigned</span>
                <form action="AssignHodServlet" method="post" class="d-inline ms-3">
                    <input type="hidden" name="deptId" value="<%= dept.getDeptId() %>"/>
                    <select name="facultyId" class="form-select form-select-sm d-inline w-auto" required>
                        <option value="" disabled selected>Select Faculty</option>
                        <%
                            for (Faculty f : facultyList) {
                        %>
                            <option value="<%= f.getFacultyId() %>"><%= f.getFacultyName() %></option>
                        <%
                            }
                        %>
                    </select>
                    <button type="submit" class="btn btn-sm btn-primary ms-2">Assign as HOD</button>
                </form>
            <%
                }
            %>
        </h4>
    </div>

    <!-- Department Info -->
    <div class="card shadow-sm border-0 mb-4">
        <div class="card-body">
            <h3 class="card-title d-flex align-items-center gap-2">
                <i class="bi bi-building"></i> <%= dept.getDeptName() %>
                <span class="badge bg-secondary ms-2">ID: <%= dept.getDeptId() %></span>
            </h3>
        </div>
    </div>

    <!-- Search -->
    <div class="row mb-4">
        <div class="col-md-6">
            <div class="input-group">
                <span class="input-group-text"><i class="bi bi-search"></i></span>
                <input type="text" id="searchFaculty" class="form-control" placeholder="Search faculty by name...">
            </div>
        </div>
    </div>

    <!-- Faculty Cards -->
    <div class="row" id="facultyContainer">

        <!-- Show HOD first -->
        <%
            if (hod != null) {
        %>
        <div class="col-12 mb-2">
            <h5 class="text-primary"><i class="bi bi-star-fill me-2"></i>Head of Department</h5>
        </div>
        <div class="col-md-6 col-lg-4 mb-4 faculty-card">
            <div class="card h-100 border border-2 border-primary shadow-sm bg-light">
                <div class="card-body">
                    <h5 class="card-title text-primary">
                        <i class="bi bi-person-circle me-2"></i><%= hod.getFacultyName() %> 
                        <span class="badge bg-primary ms-2">HOD</span>
                    </h5>
                    <p class="card-text text-muted">Faculty ID: <%= hod.getFacultyId() %></p>
                </div>
            </div>
        </div>
        <%
            }
        %>

        <!-- Divider -->
        <div class="col-12 mt-4 mb-3">
            <hr class="my-3">
            <h6 class="text-muted"><i class="bi bi-people me-2"></i>Faculty Members</h6>
        </div>

        <!-- Other Faculty -->
        <%
            boolean hasOtherFaculty = false;
            if (facultyList != null && !facultyList.isEmpty()) {
                for (Faculty faculty : facultyList) {
                    if (hod == null || faculty.getFacultyId() != hod.getFacultyId()) {
                        hasOtherFaculty = true;
        %>
        <div class="col-md-6 col-lg-4 mb-4 faculty-card">
            <div class="card h-100 border-0 shadow-sm">
                <div class="card-body">
                    <h5 class="card-title">
                        <i class="bi bi-person-circle me-2"></i><%= faculty.getFacultyName() %>
                    </h5>
                    <p class="card-text text-muted">Faculty ID: <%= faculty.getFacultyId() %></p>
                </div>
            </div>
        </div>
        <%
                    }
                }
            }
            if (!hasOtherFaculty) {
        %>
        <div class="col-12">
            <div class="alert alert-warning">No other faculty members found for this department.</div>
        </div>
        <%
            }
        %>
    </div>

    <!-- Back Button -->
    <div class="mt-4">
        <a href="viewDepartments" class="btn btn-outline-secondary">
            <i class="bi bi-arrow-left"></i> Back to Departments
        </a>
    </div>
</div>

<!-- Scripts -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Live Search
    document.getElementById("searchFaculty").addEventListener("input", function() {
        const query = this.value.toLowerCase();
        const cards = document.querySelectorAll("#facultyContainer .faculty-card");
        cards.forEach(card => {
            const name = card.textContent.toLowerCase();
            card.style.display = name.includes(query) ? "block" : "none";
        });
    });

    // Enable change button only when selection is made
    const select = document.getElementById("facultySelect");
    const changeBtn = document.getElementById("changeBtn");
    if (select && changeBtn) {
        select.addEventListener("change", function () {
            changeBtn.disabled = !select.value;
        });
    }
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>
