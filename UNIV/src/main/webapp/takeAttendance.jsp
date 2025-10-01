<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Student, model.Faculty" %>
<%@ page import="java.util.List" %>
<%@ page session="true" %>

<%
    Faculty user = (Faculty) session.getAttribute("user");
    if (user == null || (!"Faculty".equals(user.getRole()) && !"HOD".equals(user.getRole()))) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    List<Student> students = (List<Student>) request.getAttribute("students");
    Integer timetableId = (Integer) request.getAttribute("timetableId");

    if (students == null || timetableId == null) {
        out.println("<div class='alert alert-danger'>Missing student data or timetable info.</div>");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Mark Attendance</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #c3ecf7, #e2d1f9);
            font-family: 'Poppins', sans-serif;
            padding: 40px 15px;
        }

        .glass-card {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 8px 32px rgba(31, 38, 135, 0.2);
            backdrop-filter: blur(14px);
            -webkit-backdrop-filter: blur(14px);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        h3 {
            font-weight: 600;
            margin-bottom: 30px;
            text-align: center;
            color: #2c3e50;
        }

        .btn-submit {
            display: block;
            width: 100%;
            font-weight: 600;
            font-size: 1.1rem;
            border: none;
            padding: 12px;
            background: linear-gradient(to right, #667eea, #764ba2);
            color: white;
            border-radius: 8px;
            transition: background 0.3s ease, transform 0.2s ease;
        }

        .btn-submit:hover {
            background: linear-gradient(to right, #5a67d8, #6b46c1);
            transform: scale(1.02);
        }

        .form-check-inline {
            margin-right: 15px;
        }

        .table thead {
            background-color: rgba(255, 255, 255, 0.4);
        }

        .confirmation {
            display: none;
            text-align: center;
            font-weight: 600;
            color: green;
            margin-top: 20px;
        }

        /* Modal */
        .modal-confirm {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
        }

        .modal-box {
            background: white;
            border-radius: 12px;
            padding: 25px 30px;
            max-width: 400px;
            width: 90%;
            text-align: center;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }

        .modal-box h5 {
            margin-bottom: 15px;
            font-weight: 600;
        }

        .modal-box button {
            padding: 10px 20px;
            margin: 10px;
            border-radius: 6px;
            border: none;
            font-weight: 600;
            font-size: 1rem;
        }

        .modal-box .btn-yes {
            background: #28a745;
            color: white;
        }

        .modal-box .btn-no {
            background: #dc3545;
            color: white;
        }

        @media (max-width: 768px) {
            .glass-card {
                padding: 20px 15px;
            }

            h3 {
                font-size: 1.5rem;
            }
        }
    </style>
</head>
<body>

<div class="container">
    <div class="glass-card mx-auto" style="max-width: 900px;">
        <h3>📝 Mark Attendance - <%= user.getFacultyName() %></h3>

        <form id="attendanceForm" action="SubmitAttendanceServlet" method="post">
            <input type="hidden" name="timetableId" value="<%= timetableId %>" />

            <div class="table-responsive">
                <table class="table align-middle text-center table-striped">
                    <thead>
                        <tr>
                            <th>Student Name</th>
                            <th>Roll No</th>
                            <th>Attendance</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Student student : students) { %>
                            <tr>
                                <td><%= student.getStudentName() %></td>
                                <td><%= student.getRollNo() %></td>
                                <td>
                                    <label class="form-check-inline">
                                        <input type="radio" name="attendance_<%= student.getStudentId() %>" value="Present" checked> Present
                                    </label>
                                    <label class="form-check-inline ms-2">
                                        <input type="radio" name="attendance_<%= student.getStudentId() %>" value="Absent"> Absent
                                    </label>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>

            <button type="button" class="btn-submit mt-4" onclick="showModal()">✅ Confirm & Submit</button>
        </form>

        <div class="confirmation" id="confirmationMsg">
            ✅ Attendance submitted successfully!
        </div>
    </div>
</div>

<!-- Custom JS Confirm Modal -->
<div class="modal-confirm" id="confirmModal">
    <div class="modal-box">
        <h5>Are you sure you want to submit attendance?</h5>
        <button class="btn-yes" onclick="submitForm()">Yes, Submit</button>
        <button class="btn-no" onclick="closeModal()">Cancel</button>
    </div>
</div>

<script>
    function showModal() {
        document.getElementById('confirmModal').style.display = 'flex';
    }

    function closeModal() {
        document.getElementById('confirmModal').style.display = 'none';
    }

    function submitForm() {
        closeModal();
        document.getElementById("confirmationMsg").style.display = "block";
        setTimeout(() => {
            document.getElementById("confirmationMsg").style.display = "none";
        }, 5000);
        document.getElementById("attendanceForm").submit();
    }
</script>

</body>
<jsp:include page="/footer.jsp"/>
</html>
