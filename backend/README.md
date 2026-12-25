# Shopping Price Per Unit API

Local development authentication API built with Java 17+, Spring Boot, and an
H2 file database. User passwords are BCrypt-hashed; successful registration
and sign-in return a one-hour HS256 bearer token.

## Start locally

From the repository root, open PowerShell:

```powershell
cd backend
# Ensure JAVA_HOME points to an installed JDK 17 or newer.
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$env:AUTH_TOKEN_SECRET = [Convert]::ToBase64String($bytes)
.\mvnw.cmd spring-boot:run
```

The API listens on port `8081`; the Flutter web app defaults to
`http://localhost:8081` and the Android emulator uses `http://10.0.2.2:8081`.
Set `AUTH_API_BASE_URL` using Flutter's `--dart-define` option to use a
different address.

## Endpoints

- `POST /api/auth/register` with `{"email":"name@example.com","password":"at-least-8-characters"}` creates an account.
- `POST /api/auth/login` with the same fields returns an access token.
- `GET /api/auth/me` requires `Authorization: Bearer <accessToken>`.

H2 data is stored under `backend/data/`. The database is local-development
only. The API's default CORS origins and Android cleartext rule are intended
for local development; deploy behind HTTPS and configure the server, database,
secret, and allowed origins before production use. Never commit
`AUTH_TOKEN_SECRET`.

## Test

```powershell
.\mvnw.cmd test
```
