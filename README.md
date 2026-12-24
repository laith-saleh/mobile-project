# My Courses Notebook · Phase 2

## Run with Supabase

1. If the tables and storage bucket are missing, run [schema.sql](schema.sql) once in the configured Supabase project's SQL Editor.
2. Open the folder containing pubspec.yaml in VS Code, select a device (Chrome works without an Android SDK), then press F5 or click Run. From a terminal, use `flutter run`.

The project URL and publishable key default to the values in lib/main.dart. To switch projects, override both with `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`. Never put a secret or service role key in Flutter.

## Relationships

```mermaid
erDiagram
  AUTH_USERS ||--o{ COURSES : owns
  COURSES ||--o{ ENTRIES : contains
  AUTH_USERS ||--o{ STORAGE_OBJECTS : owns
  ENTRIES }o--o| STORAGE_OBJECTS : references
  AUTH_USERS {
    uuid id PK
    jsonb raw_user_meta_data
  }
  COURSES {
    int id PK
    uuid user_id FK
    text name
    text code
    text instructor
    text description
    int color
  }
  ENTRIES {
    int id PK
    int course_id FK
    text title
    text content
    text type
    timestamptz created_at
    date event_date
    boolean is_bookmarked
    text attachment_path
  }
  STORAGE_OBJECTS {
    uuid id PK
    text bucket_id
    text name
  }
```

The profile reads full_name from Auth metadata. Database policies use the authenticated UUID. Storage policies restrict each user to their UUID folder. The image reference is a path, so storage operations and database writes are separate. Interrupted saves or failed cleanup can leave unused private images.

## Two-account demonstration

1. Register A. If email confirmation is enabled, confirm the email and return to the app to log in. Create two courses and edit one. Add a dated entry to each with different dates. Bookmark one and attach a JPEG, PNG or WebP up to 5 MB.
2. Restart the app. Check the session, open the attachment, search by content, filter by type and open Bookmarks. Important Dates should show the earlier date first.
3. Edit an entry, replace the image, then remove it. Try an invalid date and verify the form rejects it.
4. From Profile and logout, sign out. Register B and confirm A's courses, notes and bookmarks are absent. Create a course as B. Sign back in as A and verify B's course is absent.
5. Delete one entry and then a course with entries. Reload and verify the deleted items are absent.

Run `flutter test` for local widget checks and `flutter analyze` for static checks.
