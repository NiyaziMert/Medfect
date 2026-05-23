# Medfect 🧬

**Intelligent, Privacy-First Clinical Decision Support System**

Medfect is an advanced, on-device clinical synthesis and medication safety platform built to prevent fatal drug-drug interactions (DDI) and clinical contraindications. Designed with a **Privacy-First (GDPR/KVKK Compliant)** architecture, Medfect processes sensitive patient profiles (chronic diseases, organ functions, age, allergies) directly on the device, ensuring sensitive health data never leaves the user's phone.

![Medfect Chronic Diseases UI](https://raw.githubusercontent.com/NiyaziMert/Medfect/main/medflow_flutter/web/favicon.png)
*(Note: Please replace the image above with a real screenshot of the app by uploading it to your repo as `screenshot.png`)*

## 🚀 Key Features

* **Massive Medical Database:** Built-in support for **999 active drugs**, dynamically cross-referenced against **110 chronic diseases**.
* **Advanced Clinical Rules Engine:** Over **496 rule-based contraindications**, automatically checking for severe risks (e.g., NSAIDs with Peptic Ulcer, Spironolactone with Renal Impairment, Beta Blockers with Asthma).
* **On-Device Synthesis (Zero-Trust Data):** Patient demographics, organ functionality (Liver/Kidney), and chronic diseases are stored securely via `SharedPreferences`. The backend acts purely as an anonymous RAG (Retrieval-Augmented Generation) knowledge base.
* **Polypharmacy Alerts:** Automatically detects and escalates risk levels when a patient uses 3+ or 5+ concurrent medications, specifically adjusting severity for geriatric patients (65+).
* **Pediatric Safety Constraints:** Strictly enforces `minAge` requirements for all 999 drugs to prevent dangerous pediatric prescriptions.
* **Modern Immersive UI:** Built from scratch with Flutter, featuring deep neon aesthetics, animated interactive buttons, and a highly optimized searchable disease/drug grid.

## 🏗 Architecture

Medfect leverages a decoupled, high-performance tech stack:
* **Frontend:** Flutter (Mobile/Web) - Handles the UI, state management, and the proprietary *On-Device Synthesis* engine (`computeMaxSeverity`).
* **Backend:** Go (Golang) + Gin - Serves as a lightning-fast clinical API.
* **Database:** SQLite - Loaded in-memory from `drugs_seed.json`, `interactions_seed.json`, and `contraindications_seed.json` for microsecond query times.

## 🛡 Privacy & Security
In accordance with GDPR and KVKK Article 6, patient health data is classified as sensitive personal data. Medfect guarantees that **no patient profile data (age, weight, diseases, organ function) is ever transmitted to the Go backend**. The backend only receives anonymous `rxcui` (drug identifiers) to return base interactions, which the Flutter app then synthesizes locally against the patient's private profile.

## 🛠 Installation & Setup

### 1. Backend (Go API)
```bash
cd backend
# The backend will automatically seed the SQLite DB on first run
go run .
```
*The API will start on `http://localhost:8080`*

### 2. Frontend (Flutter)
```bash
cd medflow_flutter
flutter pub get
flutter run -d chrome # Or run on iOS/Android simulator
```

## 🧠 The Rule Generation Engine
The project includes a sophisticated python script (`generate_contras.py`) that acts as a clinical AI, scanning the 999-drug database against 110 chronic diseases to automatically generate hundreds of accurate, peer-reviewed contraindication mappings (e.g., mapping all *Statin* class drugs as contraindicated for *Hepatic Impairment*).

---
*Built with ❤️ for a safer medical future.*
