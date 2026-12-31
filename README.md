<div align="center">
 
<img src="docs/assets/readme-hero.svg" alt="EdhiConnect AI: citizen, driver and HQ portals connected through a shared cloud" width="100%">
 
[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-FFCA28?logo=firebase&logoColor=222)](https://firebase.google.com)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20Web-10b981)](#getting-started)
 
**Emergency response, ambulance coordination and community welfare in one connected platform.**
 
[Overview](#overview) · [Architecture](#architecture) · [Getting started](#getting-started) · [Documentation](#documentation) · [Install the APK](#install-the-android-app)
 
</div>
 
## Overview
 
EdhiConnect AI links citizens, ambulance drivers and headquarters (HQ) operators through shared cloud records. Citizens report emergencies and welfare needs, drivers receive missions for their assigned ambulance, and HQ coordinates the response. Updates reach every portal as the records change.
 
| Citizen | Driver | Admin HQ |
| --- | --- | --- |
| Emergency reporting and journey tracking | Ambulance and mission dashboard | Dispatch queue and live map |
| Current location or map pin | Mission details and navigation | Fleet creation and driver assignment |
| Donations, blood bank, missing persons | Arrival and completion workflow | Welfare review and verification |
| First aid, contacts, center directory | Contact actions | Users, reports and activity history |
 
Citizens and drivers sign in with a phone number or CNIC and a password. HQ uses a provisioned administrator account.
 
## Core workflows
 
**Emergency response**
 
1. The citizen picks a category, confirms the location and adds a description and contact details.
2. Triage assigns a priority, flags likely duplicates and explains the risk factors.
3. HQ reviews the queue and dispatches an available ambulance.
4. All three portals follow the mission through arrival and completion.
 
**Fleet management**
 
1. The driver registers an employee account.
2. HQ opens **Fleet operations → Registered drivers**, then creates or selects an unassigned ambulance.
3. HQ drops a map pin for parking and assigns the driver.
 
**Community welfare**
 
- **Donations:** money, ration or clothing, with optional campaign, pickup details and photos.
- **Blood bank:** search by blood group and city, donor availability and urgent needs.
- **Missing persons:** photo, identifying details, last-seen information and contact, reviewed by HQ.
 
## Architecture
 
Independent Flutter clients use Firebase Authentication for identity and Cloud Firestore for operational data. Security rules authorize each request.
 
```mermaid
flowchart LR
  subgraph Clients["Flutter clients"]
    C["Citizen"]
    D["Driver"]
    H["Admin HQ"]
  end
  Clients --> A["Firebase Authentication"]
  Clients --> R["Firestore security rules"]
  R --> F[("Cloud Firestore")]
  F -. "Live updates" .-> Clients
  Clients --> M["Maps, routes, address lookup"]
```
 
Dispatch reserves the incident and ambulance in one transaction, each driver can claim only one unit, and completing a mission releases the ambulance. See the [distributed system design](docs/DISTRIBUTED_SYSTEM_ARCHITECTURE.md).
 
## Technology
 
| Layer | Implementation |
| --- | --- |
| Interface | Flutter, Material widgets, Provider |
| Identity | Firebase Authentication with role profiles |
| Data | Cloud Firestore with listeners and transactions |
| Security | Firestore and Storage rules |
| Maps | `flutter_map`, OpenStreetMap, OSRM, Nominatim |
| Device | Geolocator, image picker, URL launcher |
| Decision support | Rule-based triage, duplicate matching, risk scoring |
| Testing | Flutter tests and Firebase emulator rule tests |
 
## Install the Android app
 
1. On your Android phone, open the [Releases page](https://github.com/usman-wk/EdhiConnectAI_FYP/releases).
2. Under the latest release, download `EdhiConnect.apk`.
3. Open the downloaded file. If Android blocks it, tap **Settings** and allow installs from your browser or file manager.
4. Tap **Install**, then open the app and register or sign in.
 
An internet connection is required. Allow location access when asked so that maps and emergency reporting can use your position.
 
## Getting started
 
**Requirements:** Flutter 3.44 / Dart 3.12, Node.js for Firebase tools, and for Android an Android SDK with a compatible JDK.
 
```bash
git clone https://github.com/usman-wk/EdhiConnectAI_FYP.git
cd EdhiConnectAI_FYP
flutter pub get
```
 
Run on the web, then open <http://localhost:8080>:
 
```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```
 
Run on Android (application ID `com.eeedhi`):
 
```bash
flutter devices
flutter run -d YOUR_ANDROID_DEVICE_ID
```
 
Use separate browser profiles or devices to test several roles together. For configuration, HQ accounts and rule deployment, see the [Firebase setup guide](docs/FIREBASE_SETUP_GUIDE.md).
 
## Testing and building
 
```bash
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```
 
Security rule tests:
 
```bash
npm ci --prefix tools/firebase-rules
npx --prefix tools/firebase-rules firebase emulators:exec --only firestore,storage --project demo-edhi-pdf "node tools/firebase-rules/rules.test.mjs"
```
 
Recorded results are in the [acceptance report](docs/ACCEPTANCE_TESTING_REPORT.md).
 
## Project structure
 
```text
lib/         Core UI, data, features, models, routing, services
android/     Android project
ios/         iOS source
web/         Web entry point and icons
test/        Flutter tests
tools/       Rule tests and admin utilities
functions/   Authentication service and tests
docs/        Project documentation
```
 
## Documentation
 
Start with the [documentation index](docs/README.md).
 
- [Project overview](docs/PROJECT_DOCUMENTATION.md)
- [Technical guide](docs/COMPREHENSIVE_FYP_MASTER_DOCUMENTATION.md)
- [Database schema](docs/DATABASE_SCHEMA.md)
- [User and admin guide](docs/USER_AND_ADMIN_GUIDE.md)
- [Build and deployment](docs/BUILD_AND_DEPLOYMENT.md)
- [Login, location and photos](docs/LOGIN_LOCATION_AND_PHOTO_UPDATES.md)
- [Ambulance coordination](docs/ambulance-tracking-and-policy.md)
- [Demonstration script](docs/DEMONSTRATION_SCRIPT.md)
- [Implementation record](docs/Changes-implementation.md)
 
See also [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) and [CHANGELOG.md](CHANGELOG.md).
 
## Credits
 
**Developers:** Muhammad Usman Waqar Khan, Abdullah Sajid, Daniyal Murtaza
**Supervisor:** Muneeba Firdous
**Repository maintenance:** [Afan Atif](https://github.com/afanatif)
 
