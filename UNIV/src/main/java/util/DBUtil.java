package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DBUtil {

    // Provide connection to the database
    public static Connection getConnection() throws SQLException {
        try {
            // Load the database driver (MySQL example)
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Connection URL (modify for your DB credentials)
            return DriverManager.getConnection("jdbc:mysql://localhost:3306/university_db", "root", "Jvinay@2370");
        } catch (Exception e) {
            e.printStackTrace();
            throw new SQLException("Unable to connect to the database");
        }
    }

    // Close resources like Connection, PreparedStatement, and ResultSet
    public static void closeResources(Connection conn, PreparedStatement stmt, ResultSet rs) {
        try {
            if (rs != null) {
                rs.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (stmt != null) {
                stmt.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (conn != null) {
                conn.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}