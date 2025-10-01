<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Timetable, model.Subject, model.Faculty, java.util.List" %>
<%
    Timetable timetable = (Timetable) request.getAttribute("timetable");
    List<Subject> subjectList = (List<Subject>) request.getAttribute("subjectList");
    List<Faculty> facultyList = (List<Faculty>) request.getAttribute("facultyList");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Timetable</title>
    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container mt-5">
    <h2>Edit Timetable Entry</h2>

    <form action="UpdateTimetableServlet" method="post">
        <input type="hidden" name="timetableId" value="<%= timetable.getTimetableId() %>">

        <div class="form-group">
            <label>Day</label>
            <select name="day" class="form-control" required>
                <%
                    String[] days = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"};
                    for (String d : days) {
                %>
                <option value="<%= d %>" <%= d.equals(timetable.getDay()) ? "selected" : "" %>><%= d %></option>
                <% } %>
            </select>
        </div>

        <div class="form-group">
            <label>Start Time</label>
            <input type="time" name="startTime" value="<%= timetable.getStartTime().toString().substring(0,5) %>" class="form-control" required>
        </div>

        <div class="form-group">
            <label>End Time</label>
            <input type="time" name="endTime" value="<%= timetable.getEndTime().toString().substring(0,5) %>" class="form-control" required>
        </div>

        <div class="form-group">
            <label>Room No</label>
            <input type="text" name="roomNo" value="<%= timetable.getRoomNo() %>" class="form-control" required>
        </div>

        <div class="form-group">
            <label>Subject</label>
            <select name="subjectId" class="form-control" required>
                <% for (Subject s : subjectList) { %>
                <option value="<%= s.getSubjectId() %>" <%= s.getSubjectId() == timetable.getSubjectId() ? "selected" : "" %>><%= s.getCourseTitle() %></option>
                <% } %>
            </select>
        </div>

        <div class="form-group">
            <label>Faculty</label>
            <select name="facultyId" class="form-control" required>
                <% for (Faculty f : facultyList) { %>
                <option value="<%= f.getFacultyId() %>" <%= f.getFacultyId() == timetable.getFacultyId() ? "selected" : "" %>><%= f.getFacultyName() %></option>
                <% } %>
            </select>
        </div>

        <button type="submit" class="btn btn-success">Update</button>
        <a href="ViewTimetableServlet" class="btn btn-secondary">Cancel</a>
    </form>
</div>

</body>
<jsp:include page="/footer.jsp"/>
</html>
