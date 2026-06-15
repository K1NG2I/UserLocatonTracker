# UserLocationTracker

A cross-platform user tracking app I built for tracking locations with rank-based visibility, activity logging, and map-based display. The Flutter frontend supports sign-in, self-registration, and quick unlock with biometrics or PIN, while the ASP.NET Core backend handles user management, location updates, and audit logging. Features rank-based visibility rules from rank1 to rank5, periodic location tracking with power ON/OFF state, and an OpenStreetMap integration for viewing latest locations. Includes activity logs and login history for complete audit trails. Built for personal use with Flutter, ASP.NET Core, SQLite, and OpenStreetMap.

## Features

- **Rank-Based Visibility** — Users see locations based on rank hierarchy (rank1 to rank5)
- **Location Tracking** — Periodic location updates with power ON/OFF state management
- **Map Integration** — OpenStreetMap-based map showing latest visible user locations
- **Authentication** — Sign-in, self-registration, and quick unlock with biometrics or PIN
- **Activity Logging** — User activity logs and login history for audit and tracking
- **Cross-Platform** — Flutter app for macOS, iOS, Android, web, Windows, and Linux

## Screenshots
<table>
  <tr>
    <td align="center"><img src="Screenshots/screenshot1.png" alt="screenshot1" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot2.png" alt="screenshot2" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot3.png" alt="screenshot3" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot4.png" alt="screenshot4" width="220" /></td>
  </tr>
  <tr>
    <td align="center"><img src="Screenshots/screenshot5.png" alt="screenshot5" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot6.png" alt="screenshot6" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot7.png" alt="screenshot7" width="220" /></td>
    <td align="center"><img src="Screenshots/screenshot8.png" alt="screenshot8" width="220" /></td>
  </tr>
</table>

## Tech Stack

- **Frontend** — Flutter / Dart (macOS, iOS, Android, web, Windows, Linux)
- **Backend** — ASP.NET Core 8 API, C#
- **Database** — SQLite
- **Map** — OpenStreetMap (flutter_map)
