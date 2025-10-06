# Movies App (HTTP + SQLite)

Replace the TMDB API key in `lib/services/api_service.dart` (apiKey constant) with your API key.

Commands:
  flutter pub get
  flutter run

Notes:
- Uses `http` for networking and `sqflite` for local caching & bookmarks.
- Deep-link simulation: share produces `myapp://movie/<id>` which the app handles in onGenerateRoute.
