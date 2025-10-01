<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <!-- [No changes to your head section] -->
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - University Management System</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

    <style>
        /* --- Your full styling remains exactly the same --- */

        body, html {
            height: 100%;
            margin: 0;
            font-family: 'Poppins', sans-serif;
            background-color: #f8f9fa;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
        }

        .glass-card {
            background: rgba(255, 255, 255, 0.6);
            border-radius: 25px;
            padding: 2.5rem;
            box-shadow: 0 15px 50px 0 rgba(0, 0, 0, 0.15);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.8);
            animation: fadeIn 0.9s ease-out forwards;
            color: #343a40;
            max-width: 420px;
            width: 100%;
        }

        .university-logo-container {
            background: rgba(255, 255, 255, 0.9);
            padding: 18px;
            border-radius: 18px;
            margin-bottom: 1.8rem;
            display: flex;
            justify-content: center;
            align-items: center;
            box-shadow: 0 5px 12px rgba(0, 0, 0, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.95);
        }

        .university-logo {
            max-width: 160px;
            height: auto;
            display: block;
        }

        .page-title {
            color: #495057;
            font-weight: 600;
            margin-bottom: 1.8rem;
            text-align: center;
        }

        .input-group {
            position: relative;
            margin-bottom: 1.8rem;
        }

        .form-control {
            border: 1px solid #ced4da;
            background-color: #ffffff;
            border-radius: 12px;
            padding: 0.9rem 1rem 0.9rem 3.5rem;
            font-size: 1rem;
            color: #495057;
            transition: all 0.3s ease;
        }

        .form-control::placeholder {
            color: #6c757d;
        }

        .form-control:focus {
            border-color: #007bff;
            background-color: #ffffff;
            box-shadow: 0 0 0 0.25rem rgba(0, 123, 255, 0.25);
            outline: none;
        }

        .input-icon {
            position: absolute;
            left: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            color: #6c757d;
            font-size: 1.1rem;
        }

        .toggle-password {
            position: absolute;
            right: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            font-size: 1.1rem;
        }

        .btn-primary-custom {
            background: linear-gradient(45deg, #007bff, #0056b3);
            color: white;
            border: none;
            padding: 0.9rem;
            border-radius: 12px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 6px 15px rgba(0, 123, 255, 0.3);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .btn-primary-custom:hover {
            background: linear-gradient(45deg, #0056b3, #007bff);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0, 123, 255, 0.5);
        }

        .spinner-border {
            width: 1rem;
            height: 1rem;
            border-width: 0.15em;
            margin-left: 0.6rem;
            display: none;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(30px) scale(0.95);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        .alert-danger {
            background-color: #dc3545;
            color: #fff;
            border-color: #dc3545;
            margin-top: 1.8rem;
            border-radius: 10px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body>
    <div class="glass-card w-100 fade-in">
        <div class="university-logo-container">
            <img src="/UNIV/assets/JNTULOGO.jpg" alt="University Logo" class="university-logo">
        </div>
        <h3 class="page-title">University Login</h3>

        <!-- ✅ Add onsubmit handler -->
        <form action="login" method="post" onsubmit="showLoading()">
            <div class="input-group">
                <i class="fas fa-envelope input-icon"></i>
                <input type="email" name="email" class="form-control" placeholder="Email" required />
            </div>
            <div class="input-group">
                <i class="fas fa-lock input-icon"></i>
                <input type="password" id="password" name="password" class="form-control" placeholder="Password" required />
                <i class="fas fa-eye toggle-password" onclick="togglePassword()"></i>
            </div>

            <!-- ✅ Login button with spinner -->
            <button type="submit" id="loginBtn" class="btn btn-primary-custom w-100">
                <span id="btnText">Login</span>
                <span id="spinner" class="spinner-border text-light" role="status"></span>
            </button>

            <%
                String error = request.getParameter("error");
                if (error != null) {
            %>
            <div class="alert alert-danger mt-3 text-center">Invalid credentials</div>
            <% } %>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function togglePassword() {
            const passwordInput = document.getElementById("password");
            const icon = document.querySelector(".toggle-password");
            if (passwordInput.type === "password") {
                passwordInput.type = "text";
                icon.classList.remove("fa-eye");
                icon.classList.add("fa-eye-slash");
            } else {
                passwordInput.type = "password";
                icon.classList.remove("fa-eye-slash");
                icon.classList.add("fa-eye");
            }
        }

        // ✅ Show spinner and disable button
        function showLoading() {
            const btn = document.getElementById("loginBtn");
            const btnText = document.getElementById("btnText");
            const spinner = document.getElementById("spinner");

            btn.disabled = true;
            btnText.textContent = "Logging in...";
            spinner.style.display = "inline-block";
        }
    </script>
</body>
</html>
