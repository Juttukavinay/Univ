<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Timetable, java.util.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View Timetable</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    
    <!-- Bootstrap & FontAwesome -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
    
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f8f9fa;
        }
        h2 {
            font-weight: 600;
        }
        .card-header {
            cursor: pointer;
        }
        .table th, .table td {
            vertical-align: middle;
            min-width: 120px;
        }
        .badge-room {
            background-color: #6c757d;
        }
        @media (max-width: 768px) {
            .table th, .table td {
                font-size: 0.85rem;
                min-width: 100px;
            }
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container mt-5">
    <h2 class="mb-4">Timetable Overview</h2>

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger">
            <%= request.getAttribute("error") %>
        </div>
    <% } %>

    <%
        List<String> days = List.of("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday");
        Map<String, Map<String, List<Timetable>>> timetablesByDeptAndBatch =
                (Map<String, Map<String, List<Timetable>>>) request.getAttribute("timetablesByDeptAndBatch");
        Map<String, List<Timetable>> timetablesByBatch =
                (Map<String, List<Timetable>>) request.getAttribute("timetablesByBatch");
        String deptName = (String) request.getAttribute("deptName");
    %>

    <%-- Admin View --%>
    <% if (timetablesByDeptAndBatch != null) { %>
        <div class="accordion" id="deptAccordion">
            <%
                int deptIndex = 0;
                for (Map.Entry<String, Map<String, List<Timetable>>> deptEntry : timetablesByDeptAndBatch.entrySet()) {
                    String dName = deptEntry.getKey();
                    Map<String, List<Timetable>> batches = deptEntry.getValue();
                    String deptId = "dept" + deptIndex++;
            %>
            <div class="accordion-item">
                <h2 class="accordion-header" id="heading<%= deptId %>">
                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                            data-bs-target="#collapse<%= deptId %>" aria-expanded="false"
                            aria-controls="collapse<%= deptId %>">
                        <i class="fa-solid fa-building me-2"></i> <%= dName %> Department
                    </button>
                </h2>
                <div id="collapse<%= deptId %>" class="accordion-collapse collapse"
                     aria-labelledby="heading<%= deptId %>" data-bs-parent="#deptAccordion">
                    <div class="accordion-body">

                        <div class="accordion" id="batchAccordion<%= deptId %>">
                            <%
                                int batchIndex = 0;
                                for (Map.Entry<String, List<Timetable>> batchEntry : batches.entrySet()) {
                                    String batch = batchEntry.getKey();
                                    List<Timetable> batchTimetables = batchEntry.getValue();
                                    String batchId = "batch" + batchIndex++;

                                    Set<String> timeSlotsSet = new TreeSet<>();
                                    for (Timetable t : batchTimetables) {
                                        timeSlotsSet.add(t.getStartTime() + "-" + t.getEndTime());
                                    }
                                    List<String> timeSlots = new ArrayList<>(timeSlotsSet);

                                    Map<String, Map<String, Timetable>> grid = new LinkedHashMap<>();
                                    for (String day : days) {
                                        Map<String, Timetable> row = new LinkedHashMap<>();
                                        for (String slot : timeSlots) {
                                            row.put(slot, null);
                                        }
                                        grid.put(day, row);
                                    }
                                    for (Timetable t : batchTimetables) {
                                        String slot = t.getStartTime() + "-" + t.getEndTime();
                                        grid.get(t.getDay()).put(slot, t);
                                    }
                            %>
                            <div class="accordion-item">
                                <h2 class="accordion-header" id="heading<%= batchId %>">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                                            data-bs-target="#collapse<%= batchId %>" aria-expanded="false"
                                            aria-controls="collapse<%= batchId %>">
                                        <i class="fa-solid fa-users me-2"></i> Batch: <%= batch %>
                                    </button>
                                </h2>
                                <div id="collapse<%= batchId %>" class="accordion-collapse collapse"
                                     aria-labelledby="heading<%= batchId %>" data-bs-parent="#batchAccordion<%= deptId %>">
                                    <div class="accordion-body">
                                        <div class="table-responsive">
                                            <table class="table table-bordered table-hover text-center">
                                                <thead class="table-dark">
                                                    <tr>
                                                        <th>Day / Time</th>
                                                        <% for (String slot : timeSlots) { %>
                                                            <th><%= slot %></th>
                                                        <% } %>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <% for (String day : days) {
                                                        Map<String, Timetable> row = grid.get(day); %>
                                                        <tr>
                                                            <th class="bg-light"><%= day %></th>
                                                            <% for (String slot : timeSlots) {
                                                                Timetable t = row.get(slot); %>
                                                                <td>
                                                                    <% if (t != null) { %>
                                                                        <div>
                                                                            <strong><%= t.getCourseTitle() %></strong><br>
                                                                            <small class="text-muted"><%= t.getFacultyName() %></small><br>
                                                                            <span class="badge badge-room">Room: <%= t.getRoomNo() %></span>
                                                                        </div>
                                                                        <div class="mt-2 d-grid gap-1">
                                                                            <a href="EditTimetableServlet?timetableId=<%= t.getTimetableId() %>" class="btn btn-sm btn-primary">Edit</a>
                                                                            <a href="DeleteTimetableServlet?timetableId=<%= t.getTimetableId() %>" class="btn btn-sm btn-danger"
                                                                               onclick="return confirm('Are you sure you want to delete this timetable entry?');">Delete</a>
                                                                        </div>
                                                                    <% } else { %>
                                                                        <span class="text-muted">-</span>
                                                                    <% } %>
                                                                </td>
                                                            <% } %>
                                                        </tr>
                                                    <% } %>
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>

                    </div>
                </div>
            </div>
            <% } %>
        </div>

    <% } else if (timetablesByBatch != null) { %>
        <%-- HOD View --%>
        <div class="alert alert-primary">
            <strong><i class="fa-solid fa-building me-2"></i><%= deptName %> Department</strong> Timetable
        </div>
        <div class="accordion" id="hodBatchAccordion">
            <%
                int index = 0;
                for (Map.Entry<String, List<Timetable>> batchEntry : timetablesByBatch.entrySet()) {
                    String batch = batchEntry.getKey();
                    List<Timetable> batchTimetables = batchEntry.getValue();
                    String batchId = "hodBatch" + index++;

                    Set<String> timeSlotsSet = new TreeSet<>();
                    for (Timetable t : batchTimetables) {
                        timeSlotsSet.add(t.getStartTime() + "-" + t.getEndTime());
                    }
                    List<String> timeSlots = new ArrayList<>(timeSlotsSet);

                    Map<String, Map<String, Timetable>> grid = new LinkedHashMap<>();
                    for (String day : days) {
                        Map<String, Timetable> row = new LinkedHashMap<>();
                        for (String slot : timeSlots) {
                            row.put(slot, null);
                        }
                        grid.put(day, row);
                    }
                    for (Timetable t : batchTimetables) {
                        String slot = t.getStartTime() + "-" + t.getEndTime();
                        grid.get(t.getDay()).put(slot, t);
                    }
            %>
            <div class="accordion-item">
                <h2 class="accordion-header" id="heading<%= batchId %>">
                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                            data-bs-target="#collapse<%= batchId %>" aria-expanded="false"
                            aria-controls="collapse<%= batchId %>">
                        <i class="fa-solid fa-users me-2"></i> Batch: <%= batch %>
                    </button>
                </h2>
                <div id="collapse<%= batchId %>" class="accordion-collapse collapse"
                     aria-labelledby="heading<%= batchId %>" data-bs-parent="#hodBatchAccordion">
                    <div class="accordion-body">
                        <div class="table-responsive">
                            <table class="table table-bordered text-center">
                                <thead class="table-dark">
                                <tr>
                                    <th>Day / Time</th>
                                    <% for (String slot : timeSlots) { %>
                                        <th><%= slot %></th>
                                    <% } %>
                                </tr>
                                </thead>
                                <tbody>
                                <% for (String day : days) {
                                    Map<String, Timetable> row = grid.get(day); %>
                                    <tr>
                                        <th class="bg-light"><%= day %></th>
                                        <% for (String slot : timeSlots) {
                                            Timetable t = row.get(slot); %>
                                            <td>
                                                <% if (t != null) { %>
                                                    <strong><%= t.getCourseTitle() %></strong><br>
                                                    <small class="text-muted"><%= t.getFacultyName() %></small><br>
                                                    <span class="badge badge-room">Room: <%= t.getRoomNo() %></span><br>
                                                    <div class="mt-2 d-grid gap-1">
                                                        <a href="EditTimetableServlet?timetableId=<%= t.getTimetableId() %>" class="btn btn-sm btn-primary">Edit</a>
                                                        <a href="DeleteTimetableServlet?timetableId=<%= t.getTimetableId() %>" class="btn btn-sm btn-danger"
                                                           onclick="return confirm('Are you sure you want to delete this timetable entry?');">Delete</a>
                                                    </div>
                                                <% } else { %>
                                                    <span class="text-muted">-</span>
                                                <% } %>
                                            </td>
                                        <% } %>
                                    </tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    <% } else { %>
        <div class="alert alert-info">No timetable data available.</div>
    <% } %>
</div>

<!-- JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
<jsp:include page="/footer.jsp"/>
</html>
