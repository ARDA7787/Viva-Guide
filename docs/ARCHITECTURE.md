# Application Architecture

This document outlines the technical architecture for the Hyper-Personalised Heritage Story Agent application.

## 1. Overview

The application follows a client-server architecture, consisting of a native iOS frontend and a backend REST API. The backend will be responsible for managing data, while the iOS application will handle the user interface and interactions.

## 2. Frontend (iOS Application)

*   **Language:** Swift
*   **UI Framework:** SwiftUI for a modern, declarative UI
*   **Architecture:** Model-View-ViewModel (MVVM) to separate UI from business logic.
*   **Core Components:**
    *   **Location Services:** `CoreLocation` for tracking the user's location.
    *   **Mapping:** `MapKit` for displaying the interactive map and heritage site markers.
    *   **Networking:** `URLSession` or `Alamofire` for making API requests.
    *   **Multimedia:** `AVFoundation` for audio playback.
    *   **Camera and Image Recognition:** `AVFoundation` for camera access and `Vision` framework for on-device image recognition, with a fallback to a server-side API.
    *   **Offline Storage:** `Core Data` or `Realm` for caching heritage site data and multimedia content.

## 3. Backend

*   **Framework:** A lightweight and robust framework will be chosen. Given the team's expertise, we will consider either a Python-based framework like **Flask** or a Swift-based framework like **Vapor**. This will be finalized after a brief evaluation.
*   **Database:** SQLite, as specified in the requirements.
*   **API:** A RESTful API will be exposed for the iOS application.
*   **Image Recognition:** A third-party image recognition API (e.g., Google Cloud Vision, Amazon Rekognition) or a custom-trained model will be used for identifying landmarks from user-submitted photos.

## 4. Database Schema

The database will consist of the following main tables:

*   **`sites`**: Stores information about each heritage site.
    *   `id` (Primary Key)
    *   `name` (TEXT)
    *   `latitude` (REAL)
    *   `longitude` (REAL)
    *   `description` (TEXT)
    *   `history` (TEXT)
*   **`media`**: Stores multimedia content associated with each site.
    *   `id` (Primary Key)
    *   `site_id` (Foreign Key to `sites.id`)
    *   `type` (TEXT, e.g., 'image', 'audio')
    *   `url` (TEXT)
    *   `caption` (TEXT)
*   **`users`**: To store user data, if we decide to implement user accounts.
*   **`user_interactions`**: To track user engagement with sites.

## 5. Content Management System (CMS)

A simple web-based interface will be created to allow for easy management of heritage sites and their associated media content. This will interact directly with the backend API. 