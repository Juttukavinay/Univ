package model;

import java.sql.Time;

public class Timetable {

    private int timetableId;
    private int deptId;
    private String batch;
    private int year;
    private int semester;
    private String day;
    private Time startTime;
    private Time endTime;
    private int subjectId;
    private int facultyId;
    private String roomNo;
    private String courseTitle;
    private String facultyName;

    // Full constructor with course title and faculty name
    public Timetable(int timetableId, int deptId, String batch, int year, int semester,
                     String day, Time startTime, Time endTime,
                     int subjectId, int facultyId, String roomNo,
                     String courseTitle, String facultyName) {
        this.timetableId = timetableId;
        this.deptId = deptId;
        this.batch = batch;
        this.year = year;
        this.semester = semester;
        this.day = day;
        this.startTime = startTime;
        this.endTime = endTime;
        this.subjectId = subjectId;
        this.facultyId = facultyId;
        this.roomNo = roomNo;
        this.courseTitle = courseTitle;
        this.facultyName = facultyName;
    }

    // Constructor for creating new Timetable (simplified)
    public Timetable(int timetableId, int deptId, String batch, int year, int semester, String day,
                     Time startTime, Time endTime, int subjectId, int facultyId, String roomNo) {
        this.timetableId = timetableId;
        this.deptId = deptId;
        this.batch = batch;
        this.year = year;
        this.semester = semester;
        this.day = day;
        this.startTime = startTime;
        this.endTime = endTime;
        this.subjectId = subjectId;
        this.facultyId = facultyId;
        this.roomNo = roomNo;
    }

    // Constructor that accepts String inputs and parses where necessary
    public Timetable(int timetableId, String deptId, String batch, String year, String semester, String day,
                     Time startTime, Time endTime, String subjectId, String facultyId, String roomNo) {
        this.timetableId = timetableId;
        this.deptId = Integer.parseInt(deptId);
        this.batch = batch;
        this.year = Integer.parseInt(year);
        this.semester = Integer.parseInt(semester);
        this.day = day;
        this.startTime = startTime;
        this.endTime = endTime;
        this.subjectId = Integer.parseInt(subjectId);
        this.facultyId = Integer.parseInt(facultyId);
        this.roomNo = roomNo;
    }

    // Empty constructor
    public Timetable() {}

    // New constructor matching UpdateTimetableServlet usage
    public Timetable(int timetableId, String day, Time startTime, Time endTime, String roomNo, int subjectId, int facultyId) {
        this.timetableId = timetableId;
        this.day = day;
        this.startTime = startTime;
        this.endTime = endTime;
        this.roomNo = roomNo;
        this.subjectId = subjectId;
        this.facultyId = facultyId;
    }

    // Getters and Setters
    public int getTimetableId() {
        return timetableId;
    }

    public void setTimetableId(int timetableId) {
        this.timetableId = timetableId;
    }

    public int getDeptId() {
        return deptId;
    }

    public void setDeptId(int deptId) {
        this.deptId = deptId;
    }

    public String getBatch() {
        return batch;
    }

    public void setBatch(String batch) {
        this.batch = batch;
    }

    public int getYear() {
        return year;
    }

    public void setYear(int year) {
        this.year = year;
    }

    public int getSemester() {
        return semester;
    }

    public void setSemester(int semester) {
        this.semester = semester;
    }

    public String getDay() {
        return day;
    }

    public void setDay(String day) {
        this.day = day;
    }

    public Time getStartTime() {
        return startTime;
    }

    public void setStartTime(Time startTime) {
        this.startTime = startTime;
    }

    public Time getEndTime() {
        return endTime;
    }

    public void setEndTime(Time endTime) {
        this.endTime = endTime;
    }

    public int getSubjectId() {
        return subjectId;
    }

    public void setSubjectId(int subjectId) {
        this.subjectId = subjectId;
    }

    public int getFacultyId() {
        return facultyId;
    }

    public void setFacultyId(int facultyId) {
        this.facultyId = facultyId;
    }

    public String getRoomNo() {
        return roomNo;
    }

    public void setRoomNo(String roomNo) {
        this.roomNo = roomNo;
    }

    public String getCourseTitle() {
        return courseTitle;
    }

    public void setCourseTitle(String courseTitle) {
        this.courseTitle = courseTitle;
    }

    public String getFacultyName() {
        return facultyName;
    }

    public void setFacultyName(String facultyName) {
        this.facultyName = facultyName;
    }
}
