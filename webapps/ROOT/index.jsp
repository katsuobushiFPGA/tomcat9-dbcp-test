<%@ page import="java.sql.*" %>
<%@ page import="javax.sql.DataSource" %>
<%@ page import="javax.naming.InitialContext" %>
<%@ page import="javax.naming.Context" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Tomcat 9 Migration Test</title>
    <style>
        body { font-family: sans-serif; }
        .success { color: green; }
        .error { color: red; }
    </style>
</head>
<body>
<h1>Tomcat 9 DB Connection Test</h1>

<%
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    try {
        Context initContext = new InitialContext();
        Context envContext  = (Context)initContext.lookup("java:/comp/env");
        DataSource ds = (DataSource)envContext.lookup("jdbc/TestDB");

        out.println("<p>DataSource Class: " + ds.getClass().getName() + "</p>");
        
        // Try to inspect pool configuration if possible (Reflection or casting)
        // This is just for demonstration to show what underlying pool is used.
        try {
            java.lang.reflect.Method getMaxTotal = ds.getClass().getMethod("getMaxTotal");
            out.println("<p>maxTotal (configured): " + getMaxTotal.invoke(ds) + "</p>");
        } catch (Exception e) {
            out.println("<p>Could not read maxTotal: " + e.getMessage() + "</p>");
        }

        try {
            java.lang.reflect.Method getMaxWaitMillis = ds.getClass().getMethod("getMaxWaitMillis");
            out.println("<p>maxWaitMillis (configured): " + getMaxWaitMillis.invoke(ds) + "</p>");
        } catch (Exception e) {
             // Try legacy maxWait just in case
             try {
                java.lang.reflect.Method getMaxWait = ds.getClass().getMethod("getMaxWait");
                out.println("<p>maxWait (legacy): " + getMaxWait.invoke(ds) + "</p>");
             } catch (Exception ex) {
                out.println("<p>Could not read maxWaitMillis or maxWait</p>");
             }
        }

        try {
            java.lang.reflect.Method getNumActive = ds.getClass().getMethod("getNumActive");
            out.println("<p><strong>Current Active Connections: " + getNumActive.invoke(ds) + "</strong></p>");
        } catch (Exception e) {
        }

        conn = ds.getConnection();
        out.println("<p class='success'>Connection successful!</p>");

        // Sleep if requested to simulate long running query
        String sleepParam = request.getParameter("sleep");
        if (sleepParam != null) {
            try {
                long sleepTime = Long.parseLong(sleepParam);
                out.println("<p>Sleeping for " + sleepTime + " ms...</p>");
                out.flush(); // Flush buffer to send response to client
                Thread.sleep(sleepTime);
            } catch (NumberFormatException e) {
                // ignore
            }
        }

        stmt = conn.createStatement();
        rs = stmt.executeQuery("SELECT * FROM users");

        out.println("<ul>");
        while (rs.next()) {
            out.println("<li>" + rs.getString("name") + "</li>");
        }
        out.println("</ul>");

    } catch (Exception e) {
        out.println("<p class='error'>Error: " + e.getMessage() + "</p>");
        e.printStackTrace(new java.io.PrintWriter(out));
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (stmt != null) try { stmt.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>
</body>
</html>
