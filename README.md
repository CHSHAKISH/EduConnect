# EduConnect 🎓

A seamless mobile application connecting faculty and students for a more organized academic experience.
EduConnect is a **Flutter-based mobile app** designed to bridge the communication and management gap between educators and learners. It provides distinct user roles with tailored features, all powered by a real-time **Firebase backend**.

## 📸 Screenshots

Here's a glimpse of the app's clean and intuitive user interface, designed for both student and faculty role.

**Signup and Login**
<p align="center">
  <img src="readme_images/signup.jpg" alt="Signup Screen" width="250"/>
  <img src="readme_images/login.jpg" alt="Login Screen" width="250"/>
</p>

---

**Faculty and Student profiles**
<p align="center">
  <img src="readme_images/faculty profile.jpg" alt="Faculty Profile Screen" width="250"/>
  <img src="readme_images/student profile.jpg" alt="Student Profile Screen" width="250"/>  
</p>

---

**List of Faculties and Students**
<p align="center">
  <img src="readme_images/faculty list.jpg" alt="All Registered Faculties" width="250"/>
  <img src="readme_images/all students list.jpg" alt="All Registered Students" width="250"/>
</p>

---

**Faculty Dashboard**

<p align="center">
  <img src="readme_images/faculty side assignment.jpg" alt="Faculty Side Assignment Screen" width="250"/>
  <img src="readme_images/faculty side attendance.jpg" alt="Faculty Side Attendance Screen" width="250"/>
  <img src="readme_images/test marks.jpg" alt="Faculty Side Test Marks Screen" width="250"/>
</p>

<p align="center">
  <img src="readme_images/add assignment.jpg" alt="Add Assignment" width="250"/>
  <img src="readme_images/add attendance.jpg" alt="Add Attendance" width="250"/>
  <img src="readme_images/add test marks.jpg" alt="Add Test Marks" width="250"/>
</p>

---

**Student Role**

<p align="center">
  <img src="readme_images/Assignment.jpg" alt="Assignment" width="250"/>
  <img src="readme_images/submit assignment.jpg" alt="Submit Assignment" width="250"/>
</p>

<p align="center">
  <img src="readme_images/Attendance.jpg" alt="Attendance" width="250"/>
  <img src="readme_images/given test marks.jpg" alt="Given test marks" width="250"/>
</p>

---

## ✨ Features

The application is divided into two main roles, each with a specific set of features:

### 👨‍🏫 Faculty Features
- **Authentication**: Secure sign-up and login for faculty accounts.
- **Assignment Management**:
    - Create new assignments with a title, description, due date, and subject.
    - View all created assignments.
    - Drill down into assignment details, track submissions, and view answers.
- **Attendance Tracking**:
    - Take daily attendance for any subject.
    - View past attendance records by subject and date.
    - Check detailed lists of present/absent students.
- **Test Marks Management**:
    - Enter and save test marks per student/subject.
    - View a comprehensive list of marks for each student.
- **View Student List**: Access all registered students.
- **Profile Management**:
    - View/edit personal profile information.
    - Securely delete their account and data.

### 👩‍🎓 Student Features
- **Authentication**: Secure sign-up and login for student accounts.
- **Assignment Viewing & Submission**:
    - View all assignments posted by faculty.
    - Open assignment details (description, due date).
    - Submit assignments and mark them as "Done".
- **Attendance Record**:
    - View personal attendance history grouped by subject.
- **Test Marks**:
    - See personal test marks by subject.
- **Faculty List**:
    - Access all registered faculty with their subject domains.
- **Profile Management**:
    - View/edit personal profile information.
    - Securely delete their account and data.

---

## 💻 Tech Stack

- **Framework:** [Flutter](https://flutter.dev/)
- **Language:** [Dart](https://dart.dev/)
- **Backend:** [Firebase](https://firebase.google.com/)
    - **Authentication:** For secure user sign-up and login.
    - **Cloud Firestore:** As a real-time NoSQL database for all app data.
- **State Management:** [Provider](https://pub.dev/packages/provider)

---

## 🚀 Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites
Ensure you have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed on your machine.

### Installation & Setup

**Clone the Repository:**
```sh
git clone https://github.com/your-username/edu_connect.git
cd edu_connect
```

### 🔥 Set up Firebase

1. Go to the [Firebase Console](https://console.firebase.google.com/) and create a new project.
2. Add an **Android** and/or **iOS** app to your Firebase project.
3. Download the `google-services.json` file (for Android) and place it in the:
4. Enable **Authentication** (Email/Password) and **Cloud Firestore** in your Firebase project.

---

### 📦 Install Dependencies

```sh
flutter pub get
```

```sh
flutter run
```
---

## ⚖️ License
**Copyright (c) 2025 CH Shakish. All Rights Reserved.**
This project is licensed under a proprietary license. You may not use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software without explicit permission from the copyright holder.
See the LICENSE file for more details.