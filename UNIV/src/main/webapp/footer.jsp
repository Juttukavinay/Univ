<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <!-- Font Awesome CDN -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

  <style>
    .footer {
      background: linear-gradient(rgba(0,0,0,0.85), rgba(0,0,0,0.85)),
                  url('https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR9p-F91mi_1cAYv_SAm4Pe0W-fDSEt2JsrFA&s') no-repeat center center;
      background-size: cover;
      color: #ffffff; /* pure white */
      padding: 40px 20px;
      font-family: 'Segoe UI', sans-serif;
      text-shadow: 1px 1px 4px rgba(0, 0, 0, 0.7);
    }

    .footer a {
      color: #ffffff;
      text-decoration: none;
      font-weight: 500;
      transition: 0.3s ease;
    }

    .footer a:hover {
      text-decoration: underline;
      color: #f8f8f8;
    }

    .footer .social-icons a {
      margin: 0 12px;
      color: #ffffff;
      font-size: 24px;
      transition: transform 0.3s, color 0.3s;
    }

    .footer .social-icons a:hover {
      transform: scale(1.2);
      color: #00aced;
    }

    .footer hr {
      border-color: rgba(255, 255, 255, 0.3);
      margin: 20px 0;
    }

    .footer p {
      color: #ffffff;
      margin: 8px 0;
      line-height: 1.6;
    }
  </style>
</head>
<body>

<footer class="footer text-center">
  <div class="container">
    <p><strong>Contact Us:</strong> JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY-GURAJADA VIZIANAGARAM, 
    DWARAPUDI, VIZIANAGARAM, ANDHRA PRADESH - 535 003, INDIA.</p>

    <div class="social-icons mt-3 mb-3">
      <a href="https://www.facebook.com/JNTUGurajada"><i class="fab fa-facebook-f"></i></a>
      <a href="https://x.com/JNTU_Gurajada"><i class="fab fa-twitter"></i></a>
      <a href="https://www.linkedin.com/in/jntugurajada/"><i class="fab fa-linkedin-in"></i></a>
      <a href="https://www.youtube.com/@JNTUGV"><i class="fab fa-youtube"></i></a>
      <a href="https://www.instagram.com/jntu_gurajada/"><i class="fab fa-instagram"></i></a>
    </div>

    <p><a href="https://jntugv.edu.in/privacy">Privacy & Policy</a></p>

    <hr>

    <p>&copy; 2025 <a href="https://jntugv.edu.in/"><strong>JNTU-GV Vizianagaram</strong></a>. All Rights Reserved.</p>
    <p>Designed and Developed by <a href="https://dmc.jntugv.edu.in/"><strong>Digital Monitoring Cell, JNTU-GV</strong></a></p>
  </div>
</footer>

</body>
</html>
