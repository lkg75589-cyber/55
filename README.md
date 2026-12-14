# CODEVERSE

A ten-language learning-platform prototype.

## Ten language files
1. `index.html` — HTML page structure.
2. `style.css` — CSS presentation.
3. `app.js` — browser interaction and API client.
4. `Program.cs` — C# ASP.NET Core API gateway.
5. `Main.java` — Java Spring Boot service.
6. `app.py` — Python analytics API.
7. `api.php` — PHP validation endpoint.
8. `database.sql` — PostgreSQL schema.
9. `main.go` — Go health-check service.
10. `main.rs` — Rust score component.

## Important hosting note
GitHub Pages serves static files only. It can host the HTML/CSS/JavaScript front end, but it does not execute .NET, Java, Python, PHP, Go, Rust, or PostgreSQL server processes. Those components need their own runtime/hosting and must be connected over HTTP APIs. The current files are a project scaffold; they are not yet a fully deployed ten-runtime system.

## Current prototype behavior
The browser client expects a C# gateway at `http://localhost:8080`. The C# gateway exposes `GET /health` and `POST /api/students`. Configure `PYTHON_ANALYTICS_URL` to connect its optional Python health check. Java, PHP, Go, Rust, and PostgreSQL are separate components whose runtime wiring and deployment remain to be completed.
