# 🍦 Ice Cream POS — Setup & Deployment Guide

## Prerequisites
- Flutter SDK ≥ 3.10.0
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code
- Firebase project (free tier works)
- Google Play Developer account (for publishing)

---

## 1. Firebase Setup

### Step 1 — Create Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create project → "IceCreamPOS"
3. Enable Google Analytics (recommended)

### Step 2 — Add Android App
1. Package name: `com.icecreampos.app`
2. Download `google-services.json`
3. Place in `android/app/google-services.json`

### Step 3 — Enable Firebase Services
```
Firebase Console → Build:
✅ Authentication  → Email/Password, Phone
✅ Firestore       → Create database (production mode)
✅ Storage         → For product images
```

### Step 4 — Firestore Security Rules
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    match /businesses/{businessId}/{document=**} {
      allow read, write: if request.auth.uid == businessId;
    }
  }
}
```

---

## 2. Flutter Setup

```bash
# Clone / extract project
cd icecream_pos

# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build --delete-conflicting-outputs

# Run on device (debug)
flutter run

# Run on specific device
flutter run -d <device_id>

# Build release APK
flutter build apk --release --flavor prod

# Build App Bundle (for Play Store)
flutter build appbundle --release --flavor prod
```

---

## 3. Google Play Store Setup

### Step 1 — Create Keystore
```bash
keytool -genkey -v \
  -keystore ~/icecream_pos_key.jks \
  -keyalg RSA -keysize 2048 \
  -validity 10000 \
  -alias icecream_pos_key
```

### Step 2 — Configure Signing
Create `android/key.properties`:
```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=icecream_pos_key
storeFile=/path/to/icecream_pos_key.jks
```

### Step 3 — In-App Purchases (Subscriptions)

Go to **Play Console → Monetize → Subscriptions** and create:

| Product ID | Name | Price |
|---|---|---|
| `icecream_pos_basic_monthly` | Basic Monthly | ₹299/month |
| `icecream_pos_basic_yearly` | Basic Yearly | ₹2,699/year |
| `icecream_pos_pro_monthly` | Pro Monthly | ₹699/month |
| `icecream_pos_pro_yearly` | Pro Yearly | ₹5,999/year |
| `icecream_pos_enterprise_monthly` | Enterprise Monthly | ₹1,999/month |
| `icecream_pos_enterprise_yearly` | Enterprise Yearly | ₹17,999/year |

**Important:** Set up grace periods, free trials, and billing retry policies in Play Console.

### Step 4 — App Signing
Enable **Play App Signing** in Play Console (recommended).

### Step 5 — Build & Upload
```bash
flutter build appbundle --release --flavor prod
# Upload android/app/build/outputs/bundle/prodRelease/app-prod-release.aab
```

---

## 4. Subscription Backend (Firebase)

### Webhook for subscription events
Deploy this Cloud Function to handle Play Store webhooks:

```javascript
// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.playStoreWebhook = functions.pubsub
  .topic('play-store-notifications')
  .onPublish(async (message) => {
    const data = JSON.parse(Buffer.from(message.data, 'base64').toString());
    const { subscriptionNotification, packageName } = data;
    if (!subscriptionNotification) return;

    const { subscriptionId, purchaseToken, notificationType } = subscriptionNotification;
    // notificationType: 1=recovered, 2=renewed, 3=canceled, 4=purchased, 12=expired
    
    // Verify with Google Play Developer API
    // Update user subscription in Firestore
    const uid = await getUidFromPurchaseToken(purchaseToken);
    if (uid) {
      const tier = getTierFromProductId(subscriptionId);
      await admin.firestore().collection('users').doc(uid).update({
        subscriptionTier: tier,
        subscriptionActive: [1,2,4].includes(notificationType),
      });
    }
  });
```

---

## 5. Bluetooth Printer Setup

Supported printers:
- **Xprinter XP-58** (most common in India)
- **POS-58 Thermal**
- **EPSON TM-T20**
- Any ESC/POS compatible Bluetooth thermal printer

### Pairing:
1. Turn on printer
2. Enable Bluetooth on Android device
3. Pair printer from Android Settings → Bluetooth
4. In app: tap Printer icon → Select device

---

## 6. WhatsApp Integration

The app uses WhatsApp URL scheme (`wa.me`) — no API key needed.
Works with:
- WhatsApp (personal)
- WhatsApp Business

Customer must have WhatsApp installed on their device.

---

## 7. App Permissions (Android)

| Permission | Reason |
|---|---|
| INTERNET | Firebase, WhatsApp |
| BLUETOOTH / BLUETOOTH_CONNECT | Thermal printer |
| ACCESS_FINE_LOCATION | Bluetooth scanning (Android 12+) |
| com.android.vending.BILLING | In-app purchases |

---

## 8. Flavors

| Flavor | App ID | Description |
|---|---|---|
| `dev` | com.icecreampos.app.dev | Development/testing |
| `prod` | com.icecreampos.app | Production/Play Store |

```bash
flutter run --flavor dev        # Development
flutter run --flavor prod       # Production
flutter build apk --flavor prod # Release APK
```

---

## 9. Environment Variables

Create `lib/config/env.dart`:
```dart
class Env {
  static const String firebaseProjectId = 'your-project-id';
  static const String supportEmail = 'support@icecreampos.in';
  static const String privacyPolicyUrl = 'https://icecreampos.in/privacy';
  static const String termsUrl = 'https://icecreampos.in/terms';
}
```

---

## 10. Play Store Listing Checklist

- [ ] App icon: 512×512 PNG
- [ ] Feature graphic: 1024×500 PNG
- [ ] Screenshots: Phone (min 2), 7" tablet, 10" tablet
- [ ] Short description (80 chars)
- [ ] Full description (4000 chars)
- [ ] Privacy policy URL
- [ ] Content rating questionnaire
- [ ] Target audience: Business
- [ ] Category: Business → Inventory
- [ ] Tags: POS, restaurant, billing, ice cream, cafe

---

## Support

📧 support@icecreampos.in  
📱 WhatsApp: +91-XXXXXXXXXX  
🌐 icecreampos.in
