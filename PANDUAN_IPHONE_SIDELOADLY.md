# Panduan Bina & Pasang ke iPhone (Tanpa Mac — Guna Windows + GitHub Cloud + Sideloadly)

Projek ini sudah lengkap dengan konfigurasi iOS (`ios/Runner/Info.plist`, `ios/Podfile` untuk Google ML Kit `iOS 15.5+`, serta penghalaan pembesar suara iPhone) dan skrip binaan automatik **GitHub Actions macOS** di `.github/workflows/build_ios_ipa.yml`.

---

## Langkah 1: Muat Naik Projek ke GitHub untuk Bina Fail `.ipa` Secara Automatik
1. Buat satu repositori baharu di akaun **GitHub** anda (boleh *Private* atau *Public*, contohnya `shenzhen-translator`).
2. Buka PowerShell di dalam folder `e:\Quasar RS\Translator` dan jalankan arahan berikut (tukar URL kepada repo GitHub anda):
   ```powershell
   git init
   git add .
   git commit -m "Initial Android + iOS 59-language offline translator"
   git branch -M main
   git remote add origin https://github.com/<USERNAME_ANDA>/shenzhen-translator.git
   git push -u origin main
   ```
3. Buka halaman repositori GitHub anda → klik tab **`Actions`** di atas.
4. Anda akan nampak kerja **`Build iPhone IPA (Unsigned for Sideloadly)`** sedang berjalan secara automatik di atas pelayan `macos-latest` (~5–8 minit).
5. Sebaik bertanda hijau (✓), klik binaan tersebut dan muat turun fail **`MY-CN-Shenzhen-Translator-iOS-IPA`** di bahagian **Artifacts** → *unzip* untuk dapatkan fail **`MY-CN-Shenzhen-Translator-iOS.ipa`**.

---

## Langkah 2: Pasang `.ipa` ke iPhone dari Laptop Windows (Percuma)
1. Pastikan komputer Windows anda mempunyai **iTunes** dan **iCloud** versi rasmi daripada laman web Apple (bukan versi Microsoft Store) supaya driver USB iPhone lengkap.
2. Muat turun dan buka perisian percuma **Sideloadly** (https://sideloadly.io/).
3. Sambungkan iPhone anda ke laptop Windows menggunakan kabel USB dan tekan **Trust This Computer** pada skrin iPhone.
4. Di dalam Sideloadly:
   - Seret (*drag & drop*) fail **`MY-CN-Shenzhen-Translator-iOS.ipa`** ke kotak **IPA**.
   - Masukkan **Apple ID** anda (akaun Apple biasa, percuma — tidak perlu akaun berbayar).
   - Klik butang **`Start`** (masukkan kod pengesahan 2FA Apple jika diminta).
5. Selepas selesai dipasang ke iPhone:
   - Pada iPhone, buka **Settings → General → VPN & Device Management** → pilih Apple ID anda dan tekan **Trust**.
   - Jika iOS 16 ke atas meminta **Developer Mode**: buka **Settings → Privacy & Security → Developer Mode → ON** (iPhone akan *restart* sekali).

---

## Langkah 3: Aktifkan Suara & Model Offline di iPhone
1. Buka aplikasi **MY-CN Translator** di iPhone dan benarkan akses **Microphone** serta **Speech Recognition**.
2. Tekan butang **`Muat Turun AI`** di penjuru kanan atas aplikasi untuk memuat turun model AI offline (~30MB satu bahasa) bagi **Bahasa Melayu**, **English**, **中文 (Mandarin)**, atau mana-mana daripada **59 bahasa** yang anda mahukan.
3. Untuk suara TTS offline berkualiti tinggi di iPhone:
   - Buka **Settings iPhone → Accessibility → Spoken Content → Voices** → muat turun suara **Chinese (Mandarin - China mainland)** dan **Malay / English**.
4. Untuk diktasi mikrofon offline iPhone:
   - Buka **Settings iPhone → General → Keyboard** → pastikan **Enable Dictation** aktif dan tambah papan kekunci **Chinese, Simplified** & **Malay / English** (iOS akan memuat turun model diktasi *on-device* secara automatik).

> **Nota Akaun Apple ID Percuma:** Aplikasi yang dipasang melalui Sideloadly dengan Apple ID percuma sah selama **7 hari** dan boleh diperbaharui (*refresh*) semula melalui Sideloadly (USB atau Wi-Fi) tanpa kehilangan data/model bahasa yang telah dimuat turun.
