# Installation Guide

This guide provides instructions on how to set up and run the Muse heritage story application.

## Prerequisites

*   **macOS:** With Xcode and Command Line Tools installed
*   **Python 3.9+:** With `pip` and `venv`

## Backend Setup

1.  **Clone the Repository:**
    ```bash
    git clone <your-repository-url>
    cd muse
    ```

2.  **Set up Python Virtual Environment:**
    ```bash
    python3 -m venv venv
    source venv/bin/activate
    ```

3.  **Install Dependencies:**
    ```bash
    pip install -r backend/requirements.txt
    ```

4.  **Initialize the Database:**
    ```bash
    export FLASK_APP=backend/app.py
    flask db init # Only if the migrations directory doesn't exist
    flask db migrate -m "Initial migration."
    flask db upgrade
    ```

5.  **Seed the Database:**
    ```bash
    python backend/seed.py
    ```

6.  **Run the Backend Server:**
    ```bash
    gunicorn backend.app:app
    ```
    The backend server will be running at `http://127.0.0.1:8000`.

## Frontend (iOS) Setup

1.  **Open the Project in Xcode:**
    *   Navigate to `frontend/Muse/` 
    *   If there's an Xcode project file, open it directly
    *   Otherwise, create a new Xcode project and add the Swift files from `frontend/Muse/Shared/`

2.  **Configure Build Settings:**
    *   Ensure the target is set to iOS
    *   Update the bundle identifier as needed
    *   Configure signing if deploying to device

3.  **Build and Run:**
    *   Select your target device or simulator
    *   Build and run the project

## Dependencies Overview

### Backend Dependencies
- **Flask 2.3.2** - Web framework
- **Flask-SQLAlchemy 3.0.5** - Database ORM
- **Flask-Migrate 4.0.4** - Database migrations  
- **Gunicorn 21.2.0** - WSGI server for production

### Frontend (iOS)
- **SwiftUI** - UI framework
- **MapKit** - Map functionality
- **AVFoundation** - Camera access
- **Core Location** - Location services

## Deployment Notes

For production deployment:

1. Set `DATABASE_URL` environment variable for production database
2. Disable debug mode in Flask
3. Configure proper CORS settings if needed
4. Set up proper image recognition service for the `/api/recognize` endpoint

## Troubleshooting

- **Database Issues:** Delete `backend/instance/heritage.db` and re-run the setup steps
- **Location Permissions:** Ensure location permissions are granted in iOS settings
- **Camera Access:** Ensure camera permissions are granted in iOS settings
- **Backend Connection:** Verify the backend URL in `APIService.swift` matches your server address 