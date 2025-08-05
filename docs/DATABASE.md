# Database Schema

This document details the database schema for the Hyper-Personalised Heritage Story Agent application. The database is designed to be simple, and efficient for storing and retrieving location-based heritage data.

## Tables

### 1. `sites`

This table stores the core information for each heritage site.

| Column      | Data Type | Constraints         | Description                                   |
|-------------|-----------|---------------------|-----------------------------------------------|
| `id`        | INTEGER   | PRIMARY KEY AUTOINCREMENT | Unique identifier for each site.              |
| `name`      | TEXT      | NOT NULL            | The name of the heritage site.                |
| `latitude`  | REAL      | NOT NULL            | The geographical latitude of the site.        |
| `longitude` | REAL      | NOT NULL            | The geographical longitude of the site.       |
| `description` | TEXT    |                     | A short description of the site.              |
| `history`   | TEXT      |                     | A more detailed historical account of the site. |

### 2. `media`

This table stores references to the multimedia assets associated with each heritage site.

| Column    | Data Type | Constraints               | Description                                           |
|-----------|-----------|---------------------------|-------------------------------------------------------|
| `id`      | INTEGER   | PRIMARY KEY AUTOINCREMENT   | Unique identifier for each media asset.               |
| `site_id` | INTEGER   | NOT NULL, FOREIGN KEY (`sites`.`id`) | The site this media asset belongs to.                 |
| `type`    | TEXT      | NOT NULL                  | The type of media ('image', 'audio').                 |
| `url`     | TEXT      | NOT NULL                  | The URL or path to the media file.                    |
| `caption` | TEXT      |                           | A caption or description for the media asset.       |

### 3. `users` (Optional)

This table can be added later if user accounts and personalization features are implemented.

| Column         | Data Type | Constraints         | Description                               |
|----------------|-----------|---------------------|-------------------------------------------|
| `id`           | INTEGER   | PRIMARY KEY AUTOINCREMENT | Unique identifier for each user.          |
| `username`     | TEXT      | UNIQUE, NOT NULL    | The user's chosen username.               |
| `email`        | TEXT      | UNIQUE, NOT NULL    | The user's email address.                 |
| `password_hash`| TEXT      | NOT NULL            | The hashed password for the user.         |
| `created_at`   | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | The timestamp when the user was created. |

### 4. `user_interactions` (Optional)

This table can be used to track user interactions with the sites, which can be used for personalization.

| Column      | Data Type | Constraints               | Description                                   |
|-------------|-----------|---------------------------|-----------------------------------------------|
| `id`        | INTEGER   | PRIMARY KEY AUTOINCREMENT   | Unique identifier for the interaction.        |
| `user_id`   | INTEGER   | NOT NULL, FOREIGN KEY (`users`.`id`) | The user who performed the interaction.       |
| `site_id`   | INTEGER   | NOT NULL, FOREIGN KEY (`sites`.`id`) | The site that was interacted with.            |
| `action`    | TEXT      | NOT NULL                  | The type of interaction (e.g., 'view', 'photo'). |
| `timestamp` | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | The timestamp of the interaction.             |

## Relationships

*   A `site` can have multiple `media` assets (one-to-many).
*   A `user` can have multiple `interactions` (one-to-many).
*   A `site` can have multiple `interactions` (one-to-many). 