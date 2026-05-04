# Smart Security IoT System (Local-First Architecture) 🔐

A high-performance interactive security system that bridges **Flutter** and **ESP32**. This project focuses on **Local Data Persistence** and real-time hardware interaction, ensuring user privacy and offline accessibility.

## 🚀 Overview
This graduation project implements a reactive security environment. Unlike cloud-dependent systems, this project utilizes local communication and storage, making it faster and more secure for domestic environments.

## 🛠 Tech Stack
*   **Mobile Framework:** Flutter (Dart)
*   **Local Database:** Sqflite (SQLite for Flutter)
*   **Microcontroller:** ESP32
*   **Sensors:** PIR Motion Sensor, Magnetic Reed Switch, Buzzer.
*   **Communication Protocol:** [Write here: e.g., HTTP Local Server or WebSockets]

## ✨ Key Features
- **Offline Data Logging:** All security events and alerts are stored locally using **Sqflite**.
- **Interactive UI:** Real-time dashboard to monitor sensor status.
- **Privacy Focused:** No personal data or logs are sent to external cloud servers.
- **Low Latency:** Immediate response between ESP32 triggers and Mobile alerts.

## 📁 Project Structure
- `/flutter_app`: The complete Flutter source code.
- `/esp32_firmware`: C++ (Arduino) code for the sensors and communication.

## 👨‍💻 Developed by
**Abdulsalam Bakkaya** - Communication Engineering Student.
