# act1

A new Flutter project.

## Backend setup

This app consumes the .NET API through Dio.

- Set the backend base URL with `--dart-define=API_BASE_URL=http://your-server:port`.
- By default the app points to `http://10.0.2.2:5000` for Android emulator testing.
- Authentication uses JWT stored in `flutter_secure_storage` and injected automatically in protected requests.
- Expected API routes are `POST /api/auth/login`, `POST /api/auth/register`, and CRUD under `GET /api/contactos`, `GET /api/contactos/{id}`, `POST /api/contactos`, `PUT /api/contactos/{id}`, `DELETE /api/contactos/{id}`.
