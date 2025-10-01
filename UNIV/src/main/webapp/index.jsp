<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>University Management System</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    
    <style>
        body, html {
            height: 100%;
            margin: 0;
            font-family: 'Poppins', sans-serif;
            overflow: hidden; /* Prevent scrollbars if content is within viewport */
        }

        /* Dynamic gradient background */
        body {
            background: linear-gradient(135deg, #6a11cb 0%, #2575fc 100%); /* A vibrant purple-to-blue gradient */
            display: flex; /* Use flexbox for centering */
            justify-content: center; /* Center horizontally */
            align-items: center; /* Center vertically */
        }

        /* Glass card style */
        .glass-card {
            background: rgba(255, 255, 255, 0.15); /* Slightly more transparent white */
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37); /* Enhanced shadow for more depth */
            backdrop-filter: blur(10px); /* Increased blur for a more pronounced effect */
            -webkit-backdrop-filter: blur(10px); /* For Safari support */
            border: 1px solid rgba(255, 255, 255, 0.18); /* Subtle light border */
            animation: fadeIn 1.5s ease-out; /* Add a subtle fade-in animation */
        }

        /* Fade-in animation for the card */
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .btn-primary {
            background-color: #007bff; /* Bootstrap default blue */
            border-color: #007bff;
            padding: 12px 30px;
            font-size: 18px;
            border-radius: 10px;
            transition: all 0.3s ease; /* Smooth transition for hover effects */
        }

        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #004085;
            transform: translateY(-2px); /* Slight lift on hover */
            box-shadow: 0 4px 10px rgba(0, 123, 255, 0.4);
        }

        h1 {
            color: #ffffff; /* Make heading white for better contrast on glass */
            text-shadow: 1px 1px 3px rgba(0,0,0,0.2); /* Subtle text shadow */
        }

        p.lead {
            color: rgba(255, 255, 255, 0.8); /* Lighter text color for readability */
            text-shadow: 1px 1px 3px rgba(0,0,0,0.2); /* Subtle text shadow */
        }

        /* Adjust max-width for larger screens, like 4K */
        @media (min-width: 1920px) { /* For Full HD and above */
            .glass-card {
                max-width: 800px; /* Make card a bit wider on large screens */
                padding: 60px; /* Increase padding for more breathing room */
            }
            h1 {
                font-size: 3.5rem; /* Larger heading */
            }
            p.lead {
                font-size: 1.5rem; /* Larger lead paragraph */
            }
        }

        @media (min-width: 3840px) { /* For 4K displays */
            .glass-card {
                max-width: 1000px; /* Even wider on 4K */
                padding: 80px; /* More padding */
                border-radius: 30px; /* More rounded corners */
            }
            h1 {
                font-size: 5rem; /* Significantly larger heading */
            }
            p.lead {
                font-size: 2rem; /* Significantly larger lead paragraph */
            }
            .btn-primary {
                padding: 18px 40px; /* Larger button */
                font-size: 24px; /* Larger button text */
                border-radius: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="glass-card text-center">
        <h1 class="mb-4">Welcome to the University Management System</h1>
        <p class="lead mb-4">Manage your academics efficiently – whether you're an Admin, Faculty, HOD, or Student.</p>
        <a href="login.jsp" class="btn btn-primary btn-lg">Login</a>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>