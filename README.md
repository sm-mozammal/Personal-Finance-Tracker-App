# 💰 SpendArc – Personal Finance Tracker (Offline First Flutter App)

A modern **Personal Finance Tracker App** built with Flutter, following **Clean Architecture**, **BLoC state management**, and **offline-first design using Hive**.

This project is designed as a focusing on:
- Architecture quality
- Custom animations
- Offline-first system design
- Data visualization with CustomPainter

---

# 🚀 Features

## 📊 Dashboard
- Total Balance overview (animated)
- Income vs Expense summary
- Consistency Bonus (streak tracking system)
- Recent transactions list (animated UI)

---

## 📈 Analytics Page
- Custom Line Chart (Expense trend - last 7 days)
- Custom Pie Chart (Category breakdown)
- Fully built with **CustomPainter (NO packages)**

---

## 💸 Transactions
- Add / Delete transactions
- Swipe-to-delete with spring animation
- Real-time balance update

---

## 📡 Offline First System
- Works without internet
- Hive local database
- Automatic sync simulation when online
- Sync status tracking per transaction

---

## ✨ Animations
- Arc meter (CustomPainter)
- Line chart animation (path drawing)
- Particle burst effect on add transaction
- Smooth page transitions
- Spring swipe gestures

---

# 🧠 Architecture

This project follows **Clean Architecture + Feature-first structure**

# Project Structure

# Project Structure

```text
lib/
├── config/
│   ├── router/
│   └── theme/
│
├── core/
│   ├── config/
│   ├── constants/
│   ├── error/
│   ├── network/
│   ├── platform/
│   ├── streams/
│   ├── sync/
│   ├── usecases/
│   └── utils/
│
├── features/
│   ├── analytics/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── dashboard/
│   └── transaction/
│
├── shared/
│
├── injection_container.dart
└── main.dart
```
