# StudyFinder Companion Apps

This is a companion Flutter-based application package for the **StudyFinder** design. The original design is based on [Student Social App Design](https://www.figma.com/design/sFTOSiXH45YjhoNXz1ZZtM/Student-Social-App-Design).

## Project Architecture

The project is structured into three Flutter/Dart packages:
* **[study_mate_common](file:///Users/apple/Desktop/StudyFinder/study_mate_common)**: Shared models (`Student`, `Group`, `ChatMessage`, `SessionCommand`) and `FirebaseService` logic.
* **[controller_app](file:///Users/apple/Desktop/StudyFinder/controller_app)**: Companion controller/remote app that lets you control navigation and trigger alerts on the paired peer app.
* **[peer_app](file:///Users/apple/Desktop/StudyFinder/peer_app)**: Companion peer display app that receives commands from the controller.

## Setup & Running the Apps

### 1. Install Dependencies
Make sure you have Flutter installed on your machine. Install dependencies for all projects by running:
```bash
# In the root directory
(cd study_mate_common && flutter pub get)
(cd controller_app && flutter pub get)
(cd peer_app && flutter pub get)
```

### 2. Run the Applications
You can run both apps side-by-side on your desktop, browser, or emulators:
```bash
# Run the Controller App
cd controller_app
flutter run

# Run the Peer App (in another terminal window)
cd peer_app
flutter run
```

### 3. Local Syncing (Mock Mode)
By default, the apps run in **Mock/Offline Mode** using a shared local temp file syncing mechanism (`study_mate_sync.json`). You can interact with the Controller App, and all actions (tab navigation, messaging, group joining) will instantly sync to the Peer App on the same machine without any Firebase configuration!

To connect to a live cloud database, replace the credentials in [firebase_options.dart](file:///Users/apple/Desktop/StudyFinder/controller_app/lib/firebase_options.dart) with your actual Firebase project settings.