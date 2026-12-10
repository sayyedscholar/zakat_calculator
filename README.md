# 🌙 Zakat Calculator

A comprehensive Islamic Zakat calculator built with Flutter, following the **Hanafi school of jurisprudence**. Features real-time gold & silver rates, city-level rate adjustments for India, automatic location detection, and full offline support.

---

## ✨ Features

### 🕌 Islamic Excellence
- **Nisab basis**: Silver (52.5 tola / 612.36 g, recommended by most scholars) or gold (7.5 tola / 87.48 g), selectable in the app
- **Gold & silver Nisab**: Both thresholds shown with live values
- **Qur'an & Hadith carousel**: 12 authentic verses and hadith, Arabic always shown with translation and reference in your language
- **Bismillah Splash**: Dedicated startup screen with full Arabic Basmala
- **Hijri date**: Tabular Islamic calendar date displayed on the dashboard and in the tools
- **Explain calculation**: A short, referenced explanation of how the result was reached

### 🧮 Zakat Tools
- **Hawl tracker**: Save the date your wealth first reached nisab, see lunar-year progress and the due date
- **Zakat al-Fitr**: Household size, staple food and price per kg, with per-person and total amounts
- **Ramadan mode**: Hijri date, days until Ramadan, Eid date and a daily sadaqah goal
- **Rate history**: Locally stored daily gold/silver prices with a trend chart
- **Extra asset types**: Crypto, provident fund/retirement, rental income, livestock and agricultural produce
- **Ushr**: 5% (irrigated) or 10% (rain-fed) on agricultural produce, applied separately from zakat

### 📈 Real-Time Market Rates
- **Auto-update on startup**: Rates refresh automatically in the background when online
- **India rates** from the [IBJA](https://www.ibjarates.com/) benchmark (via `api.dharun.dev`) - India's official bullion rate, so it tracks Google/Goodreturns closely
- **International rates** via [gold-api.com](https://gold-api.com) - Free, no key required, no rate limits
- **Real-time currency conversion** via [open.er-api.com](https://open.er-api.com) - USD → any local currency
- **Purity breakdowns**: 24K, 22K, 18K, 14K gold + 99.9% silver
- **Grams or tola**: Enter weights in either unit
- **Offline fallback**: Accurate rates (updated December 2026) used when no internet, clearly labelled as cached/offline

### 🌍 Global & Location-Aware
- **Auto-detect location**: GPS-based location detection sets currency automatically (INR, USD, AED, SAR, GBP, PKR, and 15+ currencies)
- **City search**: Search any city worldwide via OpenStreetMap Nominatim
- **India city-wise rates**: Gold prices vary 0.5–1.5% across Indian cities due to state taxes — Mumbai, Delhi, Chennai, Kolkata, Hyderabad, Bangalore, Kochi, and 40+ cities supported
- **Country-level rates**: Correct local currency for 25+ countries worldwide

### 🌐 Multi-Language
- English, اردو, العربية, हिन्दी — including full right-to-left layout for Urdu and Arabic

### 🎨 Premium UI/UX
- Material 3 Design with Dynamic Dark Mode
- Separated Gold / Silver rate cards with purity breakdown
- City-specific rate indicator on home screen
- Text size options: small, normal, large

### 🔐 Privacy & Data
- **App lock**: Optional PIN (stored only as a SHA-256 hash) protects your data; the web build locks on reload and phones lock when backgrounded
- **Backup & restore**: Copy a JSON backup to the clipboard and paste it back later; the PIN hash is never included
- **All data local**: Everything stays on your device

> The home-screen widget is not included yet: it needs native Android/iOS code and is not supported on the web build. Shareable image quote cards are currently copy-to-clipboard text.


---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.2.0

### Installation
```bash
git clone https://github.com/sayyedscholar/zakat_calculator.git
cd zakat_calculator
flutter pub get
flutter run
```

---

## 🌐 Web Deployment (Vercel)

> Vercel does not build Flutter apps directly. Create the Flutter web output locally, then deploy the generated static files.

```bash
# 1) Build the web app locally
flutter pub get
flutter build web --release --base-href /

# 2) Deploy the generated static site from build/web
npm i -g vercel
cd build/web
vercel --prod
```

### Notes for Vercel
- Do not expect Vercel to run `flutter build web` on its servers.
- Build locally first and deploy the static `build/web` output.
- If you use Git deployment, push your source code and then deploy manually from `build/web`.

### Git update workflow
```bash
git add .
git commit -m "Prepare web deployment docs and Vercel guidance"
git push origin main
```

---

## 🏗️ Architecture

```
lib/
├── models/
│   ├── metal_rates.dart         # Gold/silver rate model with location field
│   ├── zakat_calculation.dart   # Zakat calculation data model
│   ├── hawl_record.dart         # Saved Hawl start date and amount
│   └── rate_point.dart          # One day of gold/silver price history
├── providers/
│   └── app_provider.dart        # State management, auto-update, lock, settings
├── screens/
│   ├── home_screen.dart         # Dashboard, live rates, quotes carousel, Hijri date
│   ├── calculator_screen.dart   # Zakat calculator form and breakdown
│   ├── tools_screen.dart        # Tools hub
│   ├── hawl_tracker_screen.dart # Lunar-year tracker
│   ├── fitr_screen.dart         # Zakat al-Fitr calculator
│   ├── ramadan_screen.dart      # Ramadan mode and sadaqah goal
│   ├── rate_history_screen.dart # Local price history chart
│   ├── nisab_settings_screen.dart # Nisab basis and jewellery exemption
│   ├── backup_restore_screen.dart # Clipboard JSON backup/restore
│   ├── lock_screen.dart         # PIN lock screen
│   ├── settings_screen.dart     # Language, theme, text size, security
│   └── about_screen.dart        # App info and Islamic references
├── services/
│   ├── rates_service.dart       # Live rate fetching, city adjustment, offline cache
│   ├── location_service.dart    # GPS, geocoding, city search
│   ├── storage_service.dart     # SharedPreferences persistence
│   ├── hijri_service.dart       # Tabular Hijri date conversion
│   ├── backup_service.dart      # JSON export/import
│   └── localization_service.dart # Multi-language support
├── utils/
│   └── formatting.dart          # Locale-aware number/currency formatting
└── widgets/
    ├── bismillah_splash.dart    # Startup splash screen
    └── islamic_quotes_carousel.dart # Qur'an and Hadith carousel
```

### Rate Fetching Strategy
1. **India**: `api.dharun.dev` → IBJA's official 999 gold/silver benchmark (published AM/PM). A small calibrated markup (~1.8% gold, ~9.2% silver) converts it to the retail figure Google/Goodreturns shows, then city-level adjustment is applied for 40+ Indian cities.
2. **Fallback / other countries**: `gold-api.com` → real-time XAU/XAG spot in the target currency (free, no key, no rate limit)
3. **Currency conversion**: `open.er-api.com` → USD to local currency, used for the currencies gold-api.com does not quote directly (free)
4. **Offline cache**: The last successful live rates are saved and shown when offline; a static Dec 2026 fallback (INR gold ₹13,102/gram, silver ₹170/gram) is used only on first run with no cached data.

---

## 🔐 Privacy

- All financial data stored **locally only** via SharedPreferences
- No personal data transmitted — only public market data APIs are called
- The optional app PIN is stored as a SHA-256 hash and is never included in backups
- Open source calculation logic as per Shariah

---

## 👨‍💻 Developer

**Amaanullah Sayyed** — Software Engineer  
Version: 1.3.0

---

**بَارَكَ اللّهُ فِيكَ** — Barakallahu Feekum  
Made with ❤️ for the Muslim Ummah
