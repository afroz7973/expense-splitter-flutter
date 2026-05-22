# Expense Splitter

A real-time expense splitting app built with Flutter and Django.

## Tech Stack

| Layer | Tech |
|-------|------|
| Mobile | Flutter + Dart |
| Backend | Django + Django REST Framework |
| Real-time | Django Channels + WebSockets |
| Cache | Redis |
| Database | PostgreSQL |
| ML | Google ML Kit (Receipt OCR) |
| Auth | JWT (djangorestframework-simplejwt) |
| Deploy | Railway |

## Features

- Register and login with JWT authentication
- Create groups and add members
- Add expenses split equally among group members
- Real-time updates via WebSockets — all group members see new expenses instantly
- Scan receipts with camera — ML Kit auto-detects amount and category
- View balances — who owes whom
- Settle up payments
- Backend deployed on Railway

## Architecture
Flutter App
│
├── HTTP (REST API) ──► Django (port 8000)
│                           │
└── WebSocket ──────► Daphne (port 8001)
│
Django Channels
│
Redis
│
PostgreSQL

## Local Setup

### Backend
```bash
git clone https://github.com/afroz7973/expense-splitter-backend
cd expense-splitter-backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

Start Daphne:
```bash
daphne -b 0.0.0.0 -p 8001 core.asgi:application
```

Start Redis:
```bash
docker start redis7
```

### Flutter
```bash
git clone https://github.com/afroz7973/expense-splitter-flutter
cd expense-splitter-flutter
flutter pub get
flutter run
```

## Live API
https://expense-splitter-backend-production-d0a4.up.railway.app