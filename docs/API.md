# API Documentation

This document provides documentation for the REST API of the Muse heritage story application.

## Base URL

`http://<your-server-address>:8000/api`

## Endpoints

### 1. Get All Heritage Sites

*   **URL:** `/sites`
*   **Method:** `GET`
*   **Description:** Retrieves a list of all heritage sites. Can be filtered by location.
*   **Query Parameters:**
    *   `lat` (optional): The latitude of the user's location.
    *   `lon` (optional): The longitude of the user's location.
    *   `radius` (optional): The radius (in kilometers) to search for sites around the user's location. Defaults to `5.0`.
*   **Success Response:**
    *   **Code:** 200 OK
    *   **Content:** An array of site objects.
        ```json
        [
            {
                "id": 1,
                "name": "Federal Hall",
                "latitude": 40.7075,
                "longitude": -74.0103,
                "description": "The first capitol of the United States...",
                "history": "Federal Hall, built in 1700...",
                "media": [
                    {
                        "id": 1,
                        "site_id": 1,
                        "type": "image",
                        "url": "https://.../Federal-Hall.jpg",
                        "caption": "Federal Hall National Memorial"
                    }
                ]
            }
        ]
        ```
*   **Error Response:**
    *   **Code:** 500 Internal Server Error
    *   **Content:** `{"error": "Failed to fetch sites", "details": "error message"}`

### 2. Get a Specific Heritage Site

*   **URL:** `/sites/<site_id>`
*   **Method:** `GET`
*   **Description:** Retrieves the details of a specific heritage site.
*   **URL Parameters:**
    *   `site_id` (required): The ID of the heritage site.
*   **Success Response:**
    *   **Code:** 200 OK
    *   **Content:** A site object (same structure as above).
*   **Error Response:**
    *   **Code:** 404 Not Found (if site doesn't exist)
    *   **Code:** 500 Internal Server Error
    *   **Content:** `{"error": "Failed to fetch site", "details": "error message"}`

### 3. Recognize Heritage Site from Image

*   **URL:** `/recognize`
*   **Method:** `POST`
*   **Description:** Recognizes a heritage site from an uploaded image. **Note:** This is currently a mock endpoint that simulates image recognition with a 70% success rate.
*   **Request:**
    *   **Content-Type:** `multipart/form-data`
    *   **Body:** Image file with key `image`
*   **Success Response:**
    *   **Code:** 200 OK
    *   **Content:** A site object (same structure as above).
*   **Error Responses:**
    *   **Code:** 400 Bad Request
        *   `{"error": "No image provided"}` - No image file was uploaded
        *   `{"error": "No image selected"}` - Empty filename
        *   `{"error": "Invalid image format. Please use JPEG or PNG."}` - Unsupported file type
    *   **Code:** 404 Not Found
        *   `{"error": "No sites available in database"}` - Database is empty
        *   `{"error": "No matching heritage site found in image"}` - Image recognition failed (simulated)
    *   **Code:** 500 Internal Server Error
        *   `{"error": "Failed to process image", "details": "error message"}`

## Data Models

### Site Object
```json
{
    "id": 1,
    "name": "Site Name",
    "latitude": 40.7075,
    "longitude": -74.0103,
    "description": "Brief description of the site",
    "history": "Detailed historical information about the site",
    "media": [Media objects]
}
```

### Media Object
```json
{
    "id": 1,
    "site_id": 1,
    "type": "image",  // or "audio"
    "url": "https://example.com/media.jpg",
    "caption": "Description of the media"
}
```

## Implementation Notes

1. **Distance Calculation:** The location-based filtering uses the Haversine formula for calculating distances between coordinates.

2. **Image Recognition:** The current implementation is a mock that returns random sites. In production, this should be replaced with a real image recognition service (e.g., Google Cloud Vision, AWS Rekognition).

3. **Error Handling:** All endpoints include comprehensive error handling with descriptive error messages.

4. **File Validation:** The image recognition endpoint validates file types and ensures proper multipart form data.

## Example Usage

### Fetch nearby sites
```bash
curl "http://localhost:8000/api/sites?lat=40.7128&lon=-74.0060&radius=2"
```

### Upload image for recognition
```bash
curl -X POST \
  -F "image=@/path/to/image.jpg" \
  http://localhost:8000/api/recognize
``` 