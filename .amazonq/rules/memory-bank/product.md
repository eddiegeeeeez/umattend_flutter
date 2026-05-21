# UMAttend Flutter - Product Overview

## Purpose
UMAttend is a mobile attendance management application for the University of Mindanao. It digitizes event attendance tracking using QR code-based check-in/check-out, replacing manual processes with a real-time, cross-platform solution.

## Target Users
- **Students**: Browse events, scan QR codes to check in/out, view attendance history
- **Organizers**: Create and manage events, monitor attendance in real-time
- **Admins**: Full system oversight, user management, analytics

## Key Features

### Implemented (UI Complete)
- Google OAuth login with university accounts
- Events list with status badges (upcoming, ongoing, ended, cancelled)
- Event detail view with venue, date/time, capacity progress, organizers
- QR code scanner screen for attendance check-in/check-out
- Create event screen
- Profile screen
- Bottom navigation (Events, Scan, History, Profile)
- Pull-to-refresh on events list
- Filter dialog for events
- Dark mode support

### Pending Backend Integration
- Real Google OAuth authentication
- REST API integration (Dio/Retrofit)
- QR code generation and scanning logic
- Attendance history persistence (Hive)
- Push notifications (Firebase Messaging)
- Offline support with local caching

## User Flows
1. **Login**: App opens → Login screen → Google Sign-In → Events list
2. **Attend Event**: Events list → Event detail → Scan QR (if ongoing) → Check in/out
3. **Create Event**: Events list → FAB (+) → Create event form → Submit
4. **View History**: Bottom nav → History tab → Past attendance records
5. **Profile**: Bottom nav → Profile → User info and settings

## Value Proposition
- Eliminates paper-based attendance sheets
- Real-time capacity tracking with visual progress indicators
- Secure university account authentication
- Cross-platform (iOS, Android, Web, Desktop)
