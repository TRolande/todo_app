# TODO App - 10 minute CRUD task plan

## Step 0: Repo understanding
- [x] Read current Gradle + Flutter entry files: android/build.gradle.kts, android/app/build.gradle.kts, pubspec.yaml, lib/main.dart
- [ ] Verify existing Flutter project structure under lib/

## Step 1: Android Firebase setup
- [ ] Update android/build.gradle.kts to add Google Services plugin
- [ ] Update android/app/build.gradle.kts to add Google Services plugin + Firebase dependencies
- [ ] Ensure google-services.json exists at android/app/google-services.json

## Step 2: Flutter dependencies
- [ ] Update pubspec.yaml with firebase_core and cloud_firestore packages

## Step 3: Implement Firestore CRUD service
- [ ] Create lib/services/todo_service.dart with:
  - addTodo
  - getTodosStream
  - toggleTodo
  - updateTodo
  - deleteTodo

## Step 4: Build UI
- [ ] Create lib/screens/todo_screens.dart with full working UI that uses the service

## Step 5: Firebase init + run
- [ ] Update lib/main.dart to initialize Firebase and route to Todo UI

## Step 6: Test
- [ ] Run flutter pub get
- [ ] Run flutter run
- [ ] Smoke test CRUD: add, toggle, edit, delete

