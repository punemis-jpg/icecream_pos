# 🍦 Ice Cream POS — Enterprise Flutter App

**Play Store-Ready Source Code** with Login, Subscriptions, Full POS functionality.

---

## ✅ Features Implemented

### 9 Core Features
1. **Full & Half Pricing** — Every menu item has separate Full and Half prices
2. **Order Revision** — Edit any placed order before it's served
3. **Bluetooth Thermal Printing** — ESC/POS support for Xprinter, EPSON, Star
4. **Table-wise Invoice** — Print/preview bill per table
5. **6-Tab Reports** — Daily/Weekly/Monthly + Item-wise + Table-wise + Customers
6. **Manual Discount** — Percentage or flat amount with real-time total update
7. **3 Languages** — English / मराठी / हिंदी (switch instantly)
8. **Customer Name & Mobile** — Optional capture on every order
9. **WhatsApp Schemes** — Broadcast offers to registered customers

### Auth & Subscription
- ✅ Email/Password login & registration (3-step onboarding)
- ✅ Phone OTP (Firebase)
- ✅ 14-day free Pro trial
- ✅ 4 subscription tiers: Free / Basic / Pro / Enterprise
- ✅ Google Play In-App Purchases (billing)
- ✅ Feature gating based on plan
- ✅ Subscription management screen

---

## 📁 File Index

| File | Description |
|---|---|
| `lib/main.dart` | App entry point |
| `lib/config/app_theme.dart` | Colors & themes |
| `lib/models/models.dart` | All data models |
| `lib/providers/auth_provider.dart` | Auth state |
| `lib/providers/pos_provider.dart` | POS business logic |
| `lib/providers/language_provider.dart` | EN/MR/HI i18n |
| `lib/services/auth_service.dart` | Firebase Auth |
| `lib/services/subscription_service.dart` | Google Play IAP |
| `lib/services/firestore_service.dart` | Firestore CRUD |
| `lib/services/bluetooth_print_service.dart` | Thermal printer |
| `lib/services/whatsapp_service.dart` | WhatsApp deep links |
| `lib/screens/splash/splash_screen.dart` | Animated splash |
| `lib/screens/auth/login_screen.dart` | Login (email + OTP) |
| `lib/screens/auth/register_screen.dart` | 3-step signup |
| `lib/screens/auth/otp_screen.dart` | OTP verification |
| `lib/screens/main_scaffold.dart` | Sidebar + nav |
| `lib/screens/menu/menu_screen.dart` | Menu CRUD |
| `lib/screens/order/order_screen.dart` | Order taking + cart |
| `lib/screens/order/tables_screen.dart` | Table overview |
| `lib/screens/kitchen/kitchen_screen.dart` | Live KDS |
| `lib/screens/reports/reports_screen.dart` | Analytics + WA |
| `lib/screens/subscription/subscription_screen.dart` | Plans + IAP |
| `lib/widgets/common_widgets.dart` | Reusable UI |
| `lib/widgets/invoice_widget.dart` | Receipt UI |
| `docs/SETUP_GUIDE.md` | Full setup instructions |
| `docs/ARCHITECTURE.md` | Code architecture |
| `docs/PLAY_STORE_DESCRIPTION.md` | Ready-to-use listing |

---

## 🚀 Quick Start

```bash
git clone <repo>
cd icecream_pos
flutter pub get
flutter run
```

See `docs/SETUP_GUIDE.md` for full Firebase + Play Store deployment guide.

---

## 📄 License
Commercial license. Contact for multi-seat or white-label pricing.
