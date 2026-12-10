# Melio Project : 11
# Members
Project Manager: Amaya Raymond ([amayar7])\
Communications Lead: Katlin Ramirez ([katlin-ramirez])\
Git Master: Johnae Avery ([HinaryCode])\
Design Lead: Lydia Woldemichael ([lydiarw-1])\
Quality Assurance Tester: Lillian Holliday ([Hlily70])\
Quality Assurance Tester: Kay Miranda ([Xkai90])

# About Our Software

The Melio App is intended to be an all-in-one health and wellness app, based on fitness and nutrition. Users can log exercises, create routines, track their meals, and more with only a few taps. We've included an AI advisor that can help the user design their own workout routines and dietary plans based on their own goals. 

## Platforms Tested on
- Web (Google Chrome)
- MacOS
- Android
- iOS
- Linux
- Windows
# Important Links
Kanban Board:[https://lsumail2-my.sharepoint.com/:o:/g/personal/araymo10_lsu_edu/cgqA-TVcezxaQqnz5uOdLSfeEgUBieOVzY8uWjfNEbNiBdbZTg ]

Designs: [https://www.figma.com/design/msn1BxobzUCkw9K4WbfgFE/Untitled?node-id=0-1&t=HLib4EH3e00lmZeE-1]

Styles Guide(s): [https://github.com/flutter/flutter/wiki/Style-guide-for-Flutter-repo/8cd0255c97f28f2dd7e892ede0d39ca848e98a99] [https://dart.dev/effective-dart]

# How to Run Dev and Test Environment
## Dependencies

### System & Runtime Dependencies
* **Flutter SDK:** Version `^3.9.2` (includes Dart SDK)
* **Java Development Kit (JDK):** Version `11` or higher (required to run Firebase Local Emulators)
* **Node.js & npm:** Version `18.x` or higher (required for Firebase CLI)
* **Firebase CLI (`firebase-tools`):** Version `^13.x.x`
* **Google Chrome:** (Used as the web client/debugging target)

### Application Packages 
The core packages used in this project are defined in `melio_project/pubspec.yaml`

#### Firebase & Authentication
* `firebase_core`: `^4.15.0`
* `firebase_auth`: `^6.7.0`
* `cloud_firestore`: `^6.10.0`
* `google_sign_in`: `^6.2.2`

#### AI & Environment
* `google_generative_ai`: `^0.4.7` 
* `flutter_dotenv`: `^6.0.1` - (`assets/secrets.env`)

#### Maps & Location
* `flutter_map`: `^8.0.0` 
* `latlong2`: `^0.9.1` 
* `geolocator`: `^14.0.2` 

#### UI, Styling & Fonts
* `image_picker`: `^1.1.2` (Device gallery/camera photo picker)
* `google_fonts`: `^8.1.0` 
* `flutter_svg`: `^2.3.0` 
* `cupertino_icons`: `^1.0.8` 
* `device_preview`: `^1.3.1` 

#### Networking & Utilities
* `http`: `^1.2.0` 
* `html`: `^0.15.4` 

#### Dev Dependencies
* `flutter_test`: SDK 
* `flutter_lints`: `^5.0.0` 

### Recommended IDE & Extensions
* **IDE:** [Visual Studio Code](https://code.visualstudio.com/) (Free) or [Android Studio](https://developer.android.com/studio) (Free)
* **VS Code Extensions (Free):**
  * **Flutter** (by Dart Code) - provides code completion, debugging, and widget inspector.
  * **Dart** (by Dart Code) - provides language support and syntax highlighting.

---

### Downloading Dependencies

#### 1. System Requirements & External Tools
Before running the application, make sure the following tools are installed on your machine:

1. **Flutter SDK (`^3.9.2`):**
   * Download from the official Flutter site: [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)
   * Follow the setup guide to add `flutter` to your system `PATH`.
   * Verify installation in your terminal:
     ```bash
     flutter doctor
     ```

2. **Java Development Kit (JDK 11+):**
   * Required to run the Firebase Local Emulator Suite.
   * Download a free distribution like **Eclipse Temurin (Adoptium)**: [https://adoptium.net/](https://adoptium.net/)
   * Verify installation in your terminal:
     ```bash
     java -version
     ```

3. **Node.js & Firebase CLI:**
   * Download and install Node.js (LTS version recommended): [https://nodejs.org/](https://nodejs.org/)
   * Install the Firebase CLI globally via npm:
     ```bash
     npm install -g firebase-tools
     ```
   * Log into Firebase:
     ```bash
     firebase login
     ```
   * Enter Y to any prompts that may pop up  

#### 2. Project Dependencies
Once the Flutter SDK is installed, download and install all Flutter project packages:

1. Open your terminal and navigate to the project directory:
   ```bash
   cd melio_project
   
#### 3. Run the Development Environment

You will need **two separate terminal windows or tabs** running at the same time: one for the local database emulator and one for the Flutter app.

---

**Terminal 1 (Firebase Emulators):**
Start the local Firebase Auth and Firestore emulators. Keep this terminal running in the background:
```bash
cd melio_project
flutter pub get
firebase emulators:start --import=./emulator-data --export-on-exit
```

---

**Terminal 2 (Flutter Client):**
Open a second terminal window or tab, navigate to `melio_project`, and launch the web app in Google Chrome:
```bash
cd melio_project
flutter run -d chrome
```

---

**To log into app:**

Username: melioprojectlsu@gmail.com

Password: password2026


