# Security Policy

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Report vulnerabilities privately through GitHub Security Advisories:
go to the repository's **Security** tab and click **Report a vulnerability**
(https://github.com/Albinlk/academic-litreview-agent/security/advisories/new).

Include a description, steps to reproduce, affected versions/commit, and impact.
You should receive an acknowledgement within 7 days. Please allow time for a fix
before any public disclosure.

## Supported versions

Only the latest commit on `main` receives security fixes.

## Deployment notes

This project is a development/research tool. Before exposing the backend beyond
localhost, note that it has no authentication, `POST /admin/migrate` is
unprotected, and CORS allows all origins. Put it behind authentication and
restrict CORS for any shared deployment.
