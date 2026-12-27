# 🎓 Smart Campus

### A Smarter, More Connected Campus Experience

\<p align="center">   \<img src="[https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge\&logo=android\&logoColor=white)" />   \<img src="[https://img.shields.io/badge/Backend-Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white](https://img.shields.io/badge/Backend-Supabase-3FCF8E?style=for-the-badge\&logo=supabase\&logoColor=white)" />   \<img src="[https://img.shields.io/badge/Language-Java-orange?style=for-the-badge&logo=java&logoColor=white](https://img.shields.io/badge/Language-Java-orange?style=for-the-badge\&logo=java\&logoColor=white)" />   \<img src="[https://img.shields.io/badge/UI-HTML%20%7C%20CSS%20%7C%20JavaScript-E34F26?style=for-the-badge&logo=html5&logoColor=white](https://img.shields.io/badge/UI-HTML%20%7C%20CSS%20%7C%20JavaScript-E34F26?style=for-the-badge\&logo=html5\&logoColor=white)" />   \<img src="[https://img.shields.io/badge/Status-In%20Development-blue?style=for-the-badge](https://img.shields.io/badge/Status-In%20Development-blue?style=for-the-badge)" /> \</p>

---

## 📌 Overview

**Smart Campus** is an Android-based campus management application designed to simplify communication and everyday academic activities between students, faculty members, and college administrators.

The project brings essential campus services into one centralized digital platform, reducing manual processes and making academic information more accessible.

With a modern mobile interface, role-based access architecture, attendance management, academic tools, and administrative controls, Smart Campus aims to create a more organized and connected educational environment.

## ✨ Key Features

### 👨‍🎓 Student Portal

- Personalized student dashboard.
- View daily class timetables.
- Access assignments and submission details.
- Receive college announcements and notices.
- Submit complaints and report campus issues.
- View attendance information and requests.
- Communicate with faculty members.
- Manage personal profile and notification preferences.

### 👩‍🏫 Faculty Portal

- Dedicated faculty dashboard.
- View assigned classes and subjects.
- Manage academic assignments.
- Access student-related information.
- Handle attendance requests.
- Communicate with students.
- Manage academic activities.

### 🛡️ Admin Portal

- Centralized administration dashboard.
- Manage student and faculty accounts.
- Review and approve registrations.
- Manage classes and academic information.
- Monitor complaints and attendance requests.
- View administrative audit logs.
- Manage institutional announcements.

### 📱 Additional Capabilities

- Modern mobile-first interface.
- Light and dark appearance support.
- Native Android notifications.
- Notification preferences.
- File upload support.
- Student-faculty messaging interface.
- Responsive design and intuitive navigation.
- Android back-button integration.

### 🔐 Security Architecture

- Role-based access control.
- Supabase Row Level Security (RLS).
- Account approval workflow.
- Device registration architecture.
- Secure QR attendance architecture.
- AES-256-GCM encryption and ECDH key exchange design for private messaging.
- Android WebView security restrictions.

*Some backend-dependent capabilities and integrations are still under development.*

---

## 🖥️ Technology Stack

| Technology     | Purpose                                   |
| -------------- | ----------------------------------------- |
| HTML5          | Application structure                     |
| CSS3           | Interface styling                         |
| JavaScript     | Application functionality                 |
| Java           | Native Android integration                |
| Android SDK    | Android application development           |
| WebView        | Rendering the application interface       |
| PostgreSQL     | Database management                       |
| Supabase       | Backend infrastructure and authentication |
| GitHub Actions | Automated Android APK builds              |
| Gradle         | Android build management                  |

---

## 🏗️ Project Architecture

Smart Campus follows a hybrid Android architecture, combining a web-based user interface with native Android functionality.

```text
                 SMART CAMPUS
                       |
          +------------+------------+
          |                         |
     Android App               Backend
          |                         |
      WebView                  Supabase
          |                         |
   HTML / CSS / JS          PostgreSQL
          |                    RLS Policies
    JavaScript Bridge             |
          |                  Authentication
     Native Android          Data Management
          |
   Notifications
   File Selection
   Back Navigation
```

---

## 📂 Project Structure

```text
Smart-Campus/
│
├── .github/
│   └── workflows/
│       └── build-apk.yml
│
├── app/
│   └── src/
│       └── main/
│           ├── assets/
│           │   └── index.html
│           │
│           ├── java/
│           │   └── in/
│           │       └── smartcampus/
│           │           └── app/
│           │               └── MainActivity.java
│           │
│           └── AndroidManifest.xml
│
├── backend/
│   ├── README.md
│   └── 001_smart_campus.sql
│
├── build.gradle
├── settings.gradle
├── gradle.properties
│
└── README.md
```

---

## ⚙️ Installation & Setup

### 1. Clone the Repository

```bash
git clone https://github.com/manu-2006/Smart-Campus-.git
```

### 2. Open the Project

1. Open Android Studio.
2. Select **Open Project**.
3. Choose the cloned `Smart-Campus-` directory.
4. Allow Gradle synchronization to complete.

### 3. Configure Backend

1. Create a Supabase project.
2. Open the Supabase SQL Editor.
3. Execute the SQL script:

```text
backend/001_smart_campus.sql
```

4. Configure authentication and account settings.
5. Configure the required backend functions before enabling production workflows.

Refer to [`backend/README.md`](backend/README.md) for detailed backend instructions.

### 4. Run the Application

Connect an Android device or start an emulator.

Run the application using Android Studio.

---

## 📦 Building the APK

The repository includes a GitHub Actions workflow for automating Android APK generation.

1. Open the repository on GitHub.
2. Navigate to **Actions**.
3. Select the **Build APK** workflow.
4. Click **Run workflow**.
5. Wait for the workflow to complete.
6. Download the `smart-campus-apk` artifact.
7. Extract the downloaded archive and install `app-debug.apk` on your Android device.

---

## 🔒 Database & Security

The backend uses PostgreSQL through Supabase.

The database architecture includes:

- User profiles and account roles.
- Student and faculty information.
- Academic classes and subjects.
- Assignments and submissions.
- Attendance sessions and requests.
- Announcements and notifications.
- Complaints and administrative audit logs.
- Row Level Security policies.

Database access is designed around authenticated users and their assigned roles.

**Important:** The current repository contains the frontend application and database foundation. Full Supabase client integration and production Edge Functions are additional implementation steps. The project should not be considered production-ready until those integrations and security checks are completed.

---

## 🚀 Future Enhancements

- Complete Supabase integration.
- Dynamic QR-based attendance verification.
- Face verification integration.
- Firebase Cloud Messaging.
- Real-time academic notifications.
- Advanced academic analytics.
- Improved administrative reporting.
- Multi-device encrypted messaging.
- Production-ready deployment.

---

## 🎯 Project Objective

The primary objective of Smart Campus is to develop a unified digital platform that improves communication, accessibility, and management of academic activities.

The project explores how mobile technology and modern backend infrastructure can help educational institutions move towards a more efficient and connected campus environment.

---

## 👨‍💻 Developer

**Manu Kumar P**

Master of Computer Applications (MCA) Student
Technology Enthusiast | Android & Web Development

\<p>   \<a href="[https://github.com/manu-2006](https://github.com/manu-2006)">     \<img src="[https://img.shields.io/badge/GitHub-manu--2006-181717?style=for-the-badge&logo=github](https://img.shields.io/badge/GitHub-manu--2006-181717?style=for-the-badge\&logo=github)" />   \</a> \</p>

**Repository:** [Smart Campus](https://github.com/manu-2006/Smart-Campus-)

---

\<p align="center">
&#x20; \<b>SMART CAMPUS\</b>\<br/>
&#x20; Making Campus Life Smarter, Simpler & More Connected.
&#x20; \<br/>\<br/>
&#x20; \<i>Built with dedication and a vision for smarter education.\</i>
\</p>
