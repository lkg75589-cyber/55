# CODEVERSE

A learning project showing ten technologies cooperating in one web platform.

## Ten technologies
1. HTML — page structure.
2. CSS — responsive design.
3. JavaScript — browser interactions and API requests.
4. C# / ASP.NET Core — backend API.
5. Java — separate language example.
6. Ruby — analytics HTTP service.
7. SQL / PostgreSQL — persistent student records.
8. PHP — validation endpoint example.
9. Go — lightweight service example.
10. Rust — score-processing example.

## Frontend
The static website is deployed with GitHub Pages through `.github/workflows/pages.yml`.

## Backend (local test)
Install Docker, then run from the repository root:

```sh
docker compose up --build
```

The C# API listens on `http://localhost:8080`. Test `GET /health` and submit a student using `POST /api/students` with JSON body `{"name":"Ali"}`. C# stores the student in PostgreSQL and checks the Ruby service.

## Deployment limitation
GitHub Pages hosts only HTML, CSS, and JavaScript. It does not run the backend containers. To enable real online saving, deploy the Docker Compose backend to a server that supports Docker, then set `window.CODEVERSE_API` in `app.js` to its public HTTPS URL. The online Pages frontend works as a static demonstration until that API is deployed. Replace the sample database password before any public deployment.

## No Python
This project does not use Python. Ruby is used for the analytics service.
