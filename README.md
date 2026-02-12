# UserLocationTracker

Cross-platform user tracking app with:
- Flutter client (`mobile`)
- ASP.NET Core Web API (`backend-dotnet/UserLocationTracker.Api`)
- SQLite database

## Features
- Login + self registration
- Rank hierarchy (`rank1` to `rank5`) for visibility control
- User management (admin)
- Map view (OpenStreetMap) with latest visible locations
- Tracker power button: ON/OFF logs + periodic location push
- User activity logs (power ON/OFF + location events) with rank-based access

## Project Structure
- `mobile/` Flutter app
- `backend-dotnet/UserLocationTracker.Api/` ASP.NET Core API
- `backend/` older prototype backend (not the active .NET API)

## Prerequisites
- Flutter SDK
- .NET 8 SDK
- Xcode (for iOS/macOS builds)
- CocoaPods (for iOS/macOS Flutter plugins)

## Run Backend API
```bash
cd /Users/Yash/Dev/UserLocationTracker/backend-dotnet/UserLocationTracker.Api
dotnet run
```

API starts on: `http://localhost:5000`
Swagger UI (Development): `http://localhost:5000/swagger`

## Run Flutter App (macOS)
```bash
cd /Users/Yash/Dev/UserLocationTracker/mobile
flutter pub get
flutter run -d macos
```

## Run Flutter App (iPhone)
```bash
cd /Users/Yash/Dev/UserLocationTracker/mobile
flutter pub get
flutter run -d <device_udid>
```

## Default Seed User
On backend startup, admin user is seeded.

- Username: `admin`
- Password: `admin`

## Notes
- Current SQLite connection string in `backend-dotnet/UserLocationTracker.Api/appsettings.json` points to a local absolute path:
  - `/Users/Yash/Dev/UserLocationTracker/backend/db/app.db`
- If you move this project to another machine/path, update that value.

## GitHub
Repo: `git@github.com:K1NG2I/UserLocatonTracker.git`
