# Campus Lost & Found Management System

A full-stack, end-to-end solution designed for university campuses to help students, faculty, and staff report, search, track, and recover lost and found items. This project features a robust **Flutter client application** communicating via a **REST API** with a **Node.js/Express backend**, backed by a **MySQL relational database**.

---

## 🚀 Key Features

* **User Authentication & Profile Management:** Secure registration and login using university Registration IDs. Users can also view and edit their profiles.
* **Item Reporting (Lost & Found):** Detailed reporting form including item category, serial number, color, location found/lost, date, and description.
* **Admin Verification & Status Workflow:** Hardcoded admin account (`admin@uni.edu`) with the power to approve/reject pending items before they are visible to the public feed.
* **Dynamic Search & Filtering:** Quick search bar and categorization (Lost vs Found, locations, colors) to locate items instantly.
* **Relational Database Storage:** Proper MySQL schema to maintain database integrity across users and items with auto-seeding.

---

## 🛠️ Technologies Used

### Frontend (Client-side)
* **Flutter & Dart** - Cross-platform mobile/web UI framework.
* **Provider** - State management for clean, reactive architecture.
* **HTTP** - API integration.

### Backend (Server-side)
* **Node.js** - Runtime environment.
* **Express.js** - RESTful API routing framework.
* **MySQL2** - Database connector library with promise support.
* **Dotenv** - Secure environment configuration.

### Database
* **MySQL Server** - Relational database management.

---

## 💻 Installation & Setup Instructions

### 1. Database Setup (MySQL)
1. Install and open **MySQL Server** and **MySQL Workbench**.
2. Run the SQL schema script located at `backend/schema.sql` in your MySQL Workbench query editor to create the database (`lost_found_db`), create all necessary tables (`users`, `items`), and seed sample data.
3. Keep your MySQL Server credentials ready.

### 2. Backend Configuration & Setup
1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install npm dependencies:
   ```bash
   npm install
   ```
3. Configure your environment variables. Open the `.env` file and set your database credentials:
   ```env
   PORT=5000
   DB_HOST=localhost
   DB_USER=root
   DB_PASSWORD=your_mysql_password
   DB_NAME=lost_found_db
   ```
4. Start the Node.js API server:
   ```bash
   npm start
   ```
   *The server should run on `http://localhost:5000` and confirm connection to MySQL.*

### 3. Frontend Configuration & Run
1. Open a new terminal and navigate to the project directory:
   ```bash
   cd lost_found_management_system
   ```
2. Fetch Flutter dependencies:
   ```bash
   flutter pub get
   ```
3. Choose your target device (Emulator, physical device, or Chrome web) in VS Code.
4. Run the app:
   ```bash
   flutter run
   ```

---

## 📂 Project Structure

```text
lost_found_management_system/
├── backend/                   # Node.js API Server
│   ├── db.js                  # MySQL Connection Pool
│   ├── server.sql.js          # REST API Controllers & Routes
│   ├── schema.sql             # MySQL Database Script
│   └── .env                   # DB Credentials File
└── lib/                       # Flutter Application Code
    ├── models/                # Data Models (User, Item)
    ├── providers/             # State Providers (Auth, Items)
    └── screens/               # UI Screens (Auth, Home, Reporting)
```
