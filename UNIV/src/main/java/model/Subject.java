package model;

import java.math.BigDecimal;

/**
 * Represents a subject/course in the university system.
 */
public class Subject {
    private int subjectId;
    private String courseCode;
    private String courseTitle;
    private int deptId;
    private String batch;
    private int year;
    private int semester;
    private int lectureHours;
    private int tutorialHours;
    private int practicalHours;
    private BigDecimal credits;
    private String category;

    // ✅ Default Constructor
    public Subject() {}

    // ✅ Minimal Constructor (used when only basic data is needed)
    public Subject(int subjectId, String courseTitle) {
        this.subjectId = subjectId;
        this.courseTitle = courseTitle;
    }

    // ✅ Constructor for DAO usage with batch, year, semester
    public Subject(int subjectId, String courseTitle, String batch, int year, int semester) {
        this.subjectId = subjectId;
        this.courseTitle = courseTitle;
        this.batch = batch;
        this.year = year;
        this.semester = semester;
    }

    // ✅ Constructor with basic subject info and department
    public Subject(int subjectId, String courseCode, String courseTitle, int deptId) {
        this.subjectId = subjectId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.deptId = deptId;
    }

    // ✅ Full Constructor (for detailed subject records)
    public Subject(int subjectId, String courseCode, String courseTitle, int deptId, String batch, int year, int semester,
                   int lectureHours, int tutorialHours, int practicalHours, BigDecimal credits, String category) {
        this.subjectId = subjectId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.deptId = deptId;
        this.batch = batch;
        this.year = year;
        this.semester = semester;
        this.lectureHours = lectureHours;
        this.tutorialHours = tutorialHours;
        this.practicalHours = practicalHours;
        this.credits = credits;
        this.category = category;
    }

    // ✅ Getters and Setters
    public int getSubjectId() {
        return subjectId;
    }

    public void setSubjectId(int subjectId) {
        this.subjectId = subjectId;
    }

    public String getCourseCode() {
        return courseCode;
    }

    public void setCourseCode(String courseCode) {
        this.courseCode = courseCode;
    }

    public String getCourseTitle() {
        return courseTitle;
    }

    public void setCourseTitle(String courseTitle) {
        this.courseTitle = courseTitle;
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

    public int getLectureHours() {
        return lectureHours;
    }

    public void setLectureHours(int lectureHours) {
        this.lectureHours = lectureHours;
    }

    public int getTutorialHours() {
        return tutorialHours;
    }

    public void setTutorialHours(int tutorialHours) {
        this.tutorialHours = tutorialHours;
    }

    public int getPracticalHours() {
        return practicalHours;
    }

    public void setPracticalHours(int practicalHours) {
        this.practicalHours = practicalHours;
    }

    public BigDecimal getCredits() {
        return credits;
    }

    public void setCredits(BigDecimal credits) {
        this.credits = credits;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    // ✅ Optional: toString method for debugging
    @Override
    public String toString() {
        return "Subject{" +
               "subjectId=" + subjectId +
               ", courseCode='" + courseCode + '\'' +
               ", courseTitle='" + courseTitle + '\'' +
               ", deptId=" + deptId +
               ", batch='" + batch + '\'' +
               ", year=" + year +
               ", semester=" + semester +
               ", lectureHours=" + lectureHours +
               ", tutorialHours=" + tutorialHours +
               ", practicalHours=" + practicalHours +
               ", credits=" + credits +
               ", category='" + category + '\'' +
               '}';
    }
}
