<%@ page isErrorPage="true" %>
<html>
<head><title>Error</title></head>
<body>
    <h2>An error occurred</h2>

    <% if (exception != null) { %>
        <p><b>Error Message:</b> <%= exception.getMessage() %></p>
        <pre><%= exception %></pre>
        <pre>
        <% exception.printStackTrace(new java.io.PrintWriter(out)); %>
        </pre>
    <% } else { %>
        <p><b>Error Message:</b> Unknown error occurred.</p>
    <% } %>

    <a href="index.jsp">Go back to Home</a>
</body>
</html>
