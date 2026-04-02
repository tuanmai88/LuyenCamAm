# 🎹 Ear Trainer — Trợ lý luyện cảm âm thông minh

Ứng dụng Android luyện cảm âm tích hợp vào màn hình khóa điện thoại.
Mỗi lần mở điện thoại là một bài tập nhạc lý!

---

## 📁 Cấu trúc project

```
ear_trainer/
├── lib/
│   ├── main.dart                    # Entry point
│   ├── models/
│   │   ├── note_model.dart          # Mô hình nốt nhạc, challenge
│   │   ├── user_stats.dart          # Thống kê người dùng (Hive)
│   │   └── settings_model.dart      # Cài đặt app (Hive)
│   ├── services/
│   │   ├── audio_service.dart       # Engine âm thanh (bridge Kotlin)
│   │   ├── ai_trainer_service.dart  # AI thích ứng độ khó
│   │   └── lock_screen_service.dart # Quản lý màn hình khóa
│   ├── providers/
│   │   └── app_providers.dart       # Riverpod state management
│   ├── screens/
│   │   ├── lock_screen_gate.dart    # Điều hướng vào app
│   │   ├── challenge_screen.dart    # Màn hình thử thách chính
│   │   ├── home_screen.dart         # Trang chủ / dashboard
│   │   ├── settings_screen.dart     # Cài đặt
│   │   └── stats_screen.dart        # Thống kê chi tiết
│   ├── widgets/
│   │   ├── piano_keyboard.dart      # Bàn phím piano tương tác
│   │   ├── musical_staff.dart       # Khuông nhạc (CustomPainter)
│   │   └── stats_widgets.dart       # Các widget thống kê
│   └── utils/
│       └── app_theme.dart           # Theme tối, màu vàng-nhạc
│
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml      # Permissions, services
│       ├── kotlin/com/eartrainer/app/
│       │   ├── MainActivity.kt      # Flutter + MethodChannel bridge
│       │   ├── AudioBridge.kt       # Tổng hợp âm thanh PCM gốc
│       │   ├── EarTrainerAccessibilityService.kt  # Bắt sự kiện mở khóa
│       │   └── LockScreenActivity.kt              # Overlay trên lock screen
│       └── res/
│           ├── xml/accessibility_service_config.xml
│           └── values/{strings, styles, colors}.xml
│
└── pubspec.yaml                     # Dependencies
```

---

## 🚀 Hướng dẫn cài đặt & chạy

### Yêu cầu
- Flutter SDK ≥ 3.0.0
- Android Studio hoặc VS Code
- Android device/emulator API 23+ (Android 6.0+)
- JDK 11+

### Bước 1 — Clone & cài dependencies

```bash
# Lấy project
cd ear_trainer

# Cài Flutter packages
flutter pub get
```

### Bước 2 — Chạy trên Android

```bash
# Debug mode
flutter run

# Release APK (để cài lên máy thật)
flutter build apk --release
# APK ở: build/app/outputs/flutter-apk/app-release.apk
```

### Bước 3 — Cấp quyền Accessibility (bắt buộc cho tính năng mở khóa)

Sau khi cài app:
1. Mở **Cài đặt** → **Trợ năng** (Accessibility)
2. Tìm **Ear Trainer** → Bật
3. Xác nhận cấp quyền
4. Quay lại app → bật toggle **"Thử thách khi mở khóa"**

---

## ⚙️ Kiến trúc hệ thống

### Luồng hoạt động mở khóa

```
Nhấn nút nguồn
      ↓
ScreenReceiver.onReceive(ACTION_SCREEN_ON)
      ↓
EarTrainerAccessibilityService.triggerChallenge()
      ↓
LockScreenActivity hiển thị lên trên màn hình khóa
      ↓
Flutter ChallengeScreen render (AI chọn chế độ + số nốt)
      ↓
  ┌─────────────────────┐
  │  Chế độ 1: Nghe     │  ← App phát nốt → User bấm piano
  │  Chế độ 2: Đọc      │  ← Hiện khuông nhạc → User bấm piano
  └─────────────────────┘
      ↓ Đúng tất cả
Mở khóa thành công 🔓
```

### AI Adaptive Engine

```
Lần 1-5:        → 1 nốt (beginner)
Accuracy ≥ 85%  → tăng số nốt
Accuracy 60-84% → giữ nguyên
Accuracy < 40%  → giảm số nốt, focus nốt yếu nhất
```

### Audio Synthesis (Kotlin AudioTrack)

```
Additive synthesis:
  f1 (fundamental)  × 1.00
  f2 (octave)       × 0.40
  f3 (perfect 5th)  × 0.20
  f4 (2nd octave)   × 0.10
  f6 (chord tone)   × 0.05

ADSR Envelope:
  Attack:  10ms → linear ramp
  Decay:  100ms → to 50% sustain
  Sustain: 50%  → held
  Release: 200ms → fade out
```

---

## 📱 Tính năng

| Tính năng | Mô tả |
|-----------|-------|
| 🎵 Chế độ Nghe | Phát 1–7 nốt, user bấm đúng thứ tự |
| 📜 Chế độ Đọc | Hiện khuông nhạc, user đọc & bấm |
| 🧠 AI Adaptive | Tự động điều chỉnh độ khó theo khả năng |
| 🔓 Lock Screen | Tích hợp Accessibility Service |
| 🎹 Piano ảo | 1 quãng 8, C4–C5, phím trắng + đen |
| 📊 Thống kê | Accuracy/note, streak, level, history |
| ⚙️ Cài đặt | Số nốt, tempo, volume, AI mode |
| 🌙 Dark theme | Giao diện tối sang trọng |

---

## 🎯 Roadmap tương lai

- [ ] Luyện quãng (intervals)
- [ ] Luyện hợp âm (chords)
- [ ] Luyện tiết tấu (rhythm)
- [ ] Luyện giọng điệu (scales)
- [ ] Mở rộng 2–3 quãng 8
- [ ] Chế độ thi đấu trực tuyến
- [ ] Xuất khẩu tiến trình PDF
- [ ] Nhận diện âm thanh qua microphone

---

## 📄 License

MIT License — Tự do sử dụng và phát triển thêm.

---

*Được xây dựng với Flutter 3.x + Kotlin + Riverpod + Hive*
*Âm thanh: Android AudioTrack với additive synthesis*
