<%@ page import="java.util.*, model.Department" %>
<!DOCTYPE html>
<html>
<head>
    <title>All Departments</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .card-img-top {
            height: 200px;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .card:hover .card-img-top {
            transform: scale(1.05);
        }

        .card {
            border: none;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            transition: box-shadow 0.3s ease;
        }

        .card:hover {
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
        }

        .btn-explore {
            font-weight: 500;
            font-size: 0.95rem;
        }

        h2 {
            font-weight: 700;
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container mt-5">
    <h2 class="text-center mb-4">University Departments</h2>
    <div class="row g-4">
        <%
            List<Department> departments = (List<Department>) request.getAttribute("departments");
            if (departments != null && !departments.isEmpty()) {
                for (Department dept : departments) {
                    String deptName = dept.getDeptName().toLowerCase();

                    // Set default image
                    String imageUrl = "https://source.unsplash.com/featured/400x250/?university";

                    // Custom image mapping
                    if (deptName.contains("cse") || deptName.contains("computer"))
                        imageUrl = "https://nietm.in/wp-content/uploads/2022/11/CSE2.png";
                    else if (deptName.contains("it") || deptName.contains("information"))
                        imageUrl = "https://t4.ftcdn.net/jpg/03/14/92/75/360_F_314927575_yqFMAuXFTNC6gBflR2njRZ4bQb8dAb7y.jpg";
                    else if (deptName.contains("mechanical"))
                        imageUrl = "https://media.istockphoto.com/id/695596712/photo/metal-wheel-concept.jpg?s=612x612&w=0&k=20&c=gp_Rqn-I-EfhcMZosaYx-AVKT4McurTOxvWhbKnkmp8=";
                    else if (deptName.contains("civil"))
                        imageUrl = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ3OJ4tw8qvwVGug1RMsJ72o3Itz1qLz4tujw&s";
                    else if (deptName.contains("electronics") || deptName.contains("ece"))
                        imageUrl = "https://www.cethalassery.ac.in/images/ece.jpg";
        %>
        <div class="col-md-4">
            <div class="card h-100">
                <img src="<%= imageUrl %>" class="card-img-top" alt="<%= dept.getDeptName() %>">
                <div class="card-body d-flex flex-column">
                    <h5 class="card-title text-primary"><%= dept.getDeptName() %></h5>
                    <p class="card-text">Department ID: <strong><%= dept.getDeptId() %></strong></p>
                    <div class="mt-auto">
                        <a href="viewDepartmentDetails?deptId=<%= dept.getDeptId() %>" class="btn btn-outline-primary w-100 btn-explore">
                            Explore Department
                        </a>
                    </div>
                </div>
            </div>
        </div>
        <%
                }
            } else {
        %>
        <div class="alert alert-warning text-center">No departments available.</div>
        <%
            }
        %>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>
