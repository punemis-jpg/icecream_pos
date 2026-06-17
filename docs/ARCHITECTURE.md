# 🏗️ Architecture Overview

## Tech Stack
| Layer | Technology |
|---|---|
| Framework | Flutter 3.10+ (Dart 3.0+) |
| State | Provider (ChangeNotifier) |
| Backend | Firebase (Auth + Firestore) |
| Local DB | Hive (offline-first) |
| Payments | Google Play In-App Purchase |
| Printing | bluetooth_print (ESC/POS) |
| Messaging | WhatsApp URL scheme |
| PDF | pdf + printing packages |

## Project Structure
```
lib/
├── main.dart                    ← App entry point
├── config/
│   └── app_theme.dart           ← Colors, typography, themes
├── models/
│   └── models.dart              ← All data models + subscription plans
├── providers/
│   ├── auth_provider.dart       ← Auth state + session management
│   ├── pos_provider.dart        ← POS state (menu, cart, orders, kitchen)
│   └── language_provider.dart   ← i18n (EN / MR / HI)
├── services/
│   ├── auth_service.dart        ← Firebase Auth wrapper
│   ├── subscription_service.dart← Google Play IAP
│   ├── firestore_service.dart   ← Firestore CRUD
│   ├── bluetooth_print_service.dart ← ESC/POS printing
│   └── whatsapp_service.dart    ← WA deep links
├── screens/
│   ├── splash/splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart    ← Email + Phone OTP login
│   │   ├── register_screen.dart ← 3-step onboarding
│   │   └── otp_screen.dart
│   ├── main_scaffold.dart       ← Sidebar nav + screen routing
│   ├── menu/menu_screen.dart    ← Menu CRUD + Full/Half pricing
│   ├── order/
│   │   ├── order_screen.dart    ← Cart + customer + discount + place
│   │   └── tables_screen.dart   ← Table overview + billing
│   ├── kitchen/kitchen_screen.dart ← 3-column KDS
│   ├── reports/reports_screen.dart ← 6-tab analytics + WA schemes
│   └── subscription/subscription_screen.dart ← Plans + IAP
└── widgets/
    ├── common_widgets.dart      ← Reusable UI components
    └── invoice_widget.dart      ← Receipt preview + print + WA send
```

## Subscription Feature Gates
| Feature | Free | Basic | Pro | Enterprise |
|---|---|---|---|---|
| Tables | 3 | 6 | ∞ | ∞ |
| Menu items | 10 | 50 | ∞ | ∞ |
| Kitchen display | ❌ | ✅ | ✅ | ✅ |
| Reports | ❌ | ✅ | ✅ | ✅ |
| Bluetooth print | ❌ | ✅ | ✅ | ✅ |
| WhatsApp | ❌ | ❌ | ✅ | ✅ |
| Customer DB | ❌ | ❌ | ✅ | ✅ |
| WA Schemes | ❌ | ❌ | ✅ | ✅ |
| Multi-language | ❌ | ✅ | ✅ | ✅ |
| Multi-outlet | ❌ | ❌ | ❌ | ✅ |

## Data Flow
```
User taps item → PosProvider.addToCart()
                        ↓
User taps Place Order → PosProvider.placeOrder()
                        ↓
Order added to kTickets.new[] + allOrders[]
                        ↓
KitchenScreen reads pos.newOrders (reactive)
                        ↓
Kitchen taps Start Prep → pos.moveToPrep()
                        ↓
Kitchen taps Ready → pos.moveToReady()
                        ↓
Kitchen taps Serve+Bill → pos.serveOrder() + InvoiceWidget.show()
```

## Offline Support
- Menu items cached in Hive (local NoSQL)
- Orders queued in Hive when offline
- Sync to Firestore when connection restored
- Use `connectivity_plus` to detect state
