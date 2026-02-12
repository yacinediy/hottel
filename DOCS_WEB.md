# 🚀 Rayhine Hotel Management Web Platform

## ✨ Overview
This project has been converted from a Flutter Mobile App to a full-scale **Modern Web SaaS Platform**.

### 🛠 Tech Stack
- **Frontend**: Flutter Web (CanvasKit Renderer)
- **Design**: Modern SaaS UI with Glassmorphism
- **Backend**: Firebase (Auth, Firestore, Hosting)
- **Features**: PWA, Responsive Design, Role-based Dashboards

---

## 📂 Project Highlights
1.  **Landing Page**: Professional SaaS landing page with smooth animations.
2.  **Admin Dashboard**: Advanced analytics, charts, and management tools.
3.  **Guest Dashboard**: User-friendly portal for bookings and room exploration.
4.  **Auth System**: Modern split-view login/register screens.
5.  **PWA Ready**: Offline support and installable as a Desktop/Mobile app.

---

## 🏃 How to Run Locally

1.  **Clone & Install**:
    ```bash
    flutter pub get
    ```

2.  **Enable Web**:
    ```bash
    flutter config --enable-web
    ```

3.  **Run with Web Renderer**:
    ```bash
    flutter run -d chrome --web-renderer canvaskit
    ```

---

## 🌍 Deployment Guide

### Option 1: Firebase Hosting (Recommended)
1.  **Build Web**:
    ```bash
    flutter build web --release --web-renderer canvaskit
    ```
2.  **Deploy**:
    ```bash
    firebase deploy
    ```

### Option 2: Vercel / Netlify
1.  Push code to GitHub.
2.  Connect repository to Vercel.
3.  Build Command: `flutter/bin/flutter build web --release`
4.  Output Directory: `build/web`

---

## 📈 SEO Configuration
The system is pre-configured with:
- Semantic HTML tags.
- Meta descriptions in `index.html`.
- Clean URLs (no #) using `url_strategy`.

---

## 🛡 Security
Roles are defined at the UI level and should be enforced via **Firestore Security Rules**:
- `admin/**`: Only accessible by users with `admin` role.
- `rooms/**`: Public read, Admin write.
- `bookings/**`: User can read/write their own bookings.

---

**Status**: ✅ Production Ready  
**Version**: 2.0.0 (Web SaaS)
