# Employee Visit Tracker

A Flutter-based Employee Visit Tracker application designed to manage employee visit information with local data persistence using SharedPreferences.

## Features

- Secure login screen
- Local login session persistence
- Add employee visits
- Edit employee visits
- Delete employee visits
- Search visits by employee name, phone number, status, or date
- Visit status management
- Visit date selection
- Latitude and longitude storage
- Visit remarks
- Pull-to-refresh visit list
- Professional and responsive UI
- Offline local storage using SharedPreferences

## Demo Login

**Email:** admin@test.com

**Password:** 123456

## Tech Stack

- Flutter
- Dart
- Material 3
- SharedPreferences
- Local JSON storage

## Project Structure

```text
lib/
│
├── main.dart
│
├── login_screen.dart
│
├── employee_visit_tracker.dart
│
├── models/
│   └── visit.dart
│
└── services/
    └── visit_storage.dart