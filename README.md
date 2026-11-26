# 🦆 TUBBZ Yourself - 3D Avatar Customizer & Generator

A modern, high-performance Flutter application built with **MVVM Architecture** that allows users to create, customize, and generate personalized 3D duck avatars (**TUBZZ**) using interactive 3D assets and AI processing.

---

## 🚀 Key Features

* **🎭 3D Avatar Customization:** Interactive 3D model viewing and real-time customization using `.glb` 3D duck models (`model_viewer_plus`).
* **✨ AI Tubbz Generation:** Upload photos via camera or gallery to generate personalized duck avatars through backend AI endpoints.
* **⚡ Instant Guest / Demo Mode:** Seamless access to the entire application without blocking on external server status or credentials.
* **📱 Modern UI & Fluid Animations:** Smooth carousel sliders, floating duck animations, and polished Material 3 design with Google Fonts (`Poppins`).
* **🎨 Outfits, Accessories & Backgrounds:** Dynamic selection of outfits, accessories, and custom background scenes.
* **💾 Local State & Persistence:** Robust offline caching and preference storage with `shared_preferences`.

---

## 🛠 Tech Stack & Architecture

* **Framework:** [Flutter](https://flutter.dev) (v3.47+) & [Dart](https://dart.dev)
* **Architecture:** MVVM (Model-View-ViewModel) with Clean Separation of Concerns
* **State Management:** [`provider`](https://pub.dev/packages/provider)
* **3D Rendering:** [`model_viewer_plus`](https://pub.dev/packages/model_viewer_plus)
* **Networking:** [`http`](https://pub.dev/packages/http) with Multipart file uploading
* **Image Processing:** [`image`](https://pub.dev/packages/image), [`flutter_image_compress`](https://pub.dev/packages/flutter_image_compress), [`image_picker`](https://pub.dev/packages/image_picker)
* **Build System:** Android Gradle Plugin 8.11+, Gradle 9.1+, Kotlin 2.2+

---

## 📂 Project Structure

```text
lib/
├── main.dart                  # Application entry point and MultiProvider setup
├── models/                    # Data models
│   ├── accessory_model.dart   # Duck accessories data model
│   ├── background_model.dart  # Custom background data model
│   └── outfit_model.dart      # Outfit model
├── services/                  # Network & API services
│   └── api_services.dart      # REST APIs (Auth, Generate Tubbz, Outfits, etc.)
├── viewmodels/                # MVVM ViewModels
│   ├── customize_viewmodel.dart   # Customizer state & outfit selection
│   ├── processing_viewmodel.dart  # AI generation pipeline state
│   └── upload_viewmodel.dart      # Photo capture and image selection state
├── views/                     # Screens & UI
│   ├── signin_screen.dart     # Authentication & quick access login screen
│   ├── signup_screen.dart     # Account registration screen
│   ├── home_page.dart         # Main landing dashboard with 3D showcase
│   ├── main_screen.dart       # Bottom navigation container
│   ├── upload_page.dart       # Image upload (Camera/Gallery)
│   ├── customize_screen.dart  # 3D model customizer
│   ├── processing_screen.dart # AI generation loading screen
│   └── result_screen.dart     # Final avatar preview and export
└── widgets/                   # Reusable UI components
    └── custom_bottom_navbar.dart
```

---

## 💻 Getting Started

### Prerequisites
* Flutter SDK (3.24+ or 3.47+)
* Android SDK (API 34+)
* Java Development Kit (JDK 17, 21, or 25)

### Setup & Run
1. **Clone the repository:**
   ```bash
   git clone https://github.com/hamzatechapp/TUBZZYOURSELF.git
   cd TUBZZYOURSELF
   ```

2. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run on connected device / emulator:**
   ```bash
   flutter run
   ```

4. **Build Release APK:**
   ```bash
   flutter build apk
   ```
   The built APK will be located at:
   `build/app/outputs/flutter-apk/app-release.apk`

---

## 👤 Author
* **Hamza Shahzad** - [hamzatechapp](https://github.com/hamzatechapp)
* Flutter & Mobile Solutions Developer
