# RN Architect Puzzle Quest

Mobile puzzle game bertema arsitektur untuk RN_ARCHITECT, dibuat dengan Flutter, Firebase, Provider, dan go_router. Gameplay dimulai dari papan kosong: semua potongan gambar berada di tray acak, lalu pemain drag and drop setiap piece ke slot yang benar.

## Fitur Utama

- Splash screen dengan animasi blueprint.
- Onboarding 3 slide dan status tersimpan di Shared Preferences.
- Home lobby game dengan score, best time, completed puzzle, rank.
- Difficulty Easy 3x3, Medium 4x4, Hard 5x5, Expert 6x6.
- Puzzle selection dari Cloud Firestore, dengan fallback puzzle lokal jika Firebase kosong/offline.
- Drag and drop puzzle dari tray ke board kosong, bukan sliding puzzle.
- Timer tanpa batas waktu, moves, live score, hint, preview unlimited, shuffle, pause, restart.
- Result screen dengan confetti, stars, badge, dan score formula.
- Leaderboard dari Firestore dengan fallback local scores.
- Collection/gallery, settings, dan About RN_ARCHITECT.

## Package Yang Dipakai

Dependency utama ada di `pubspec.yaml`:

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `firebase_storage`
- `shared_preferences`
- `provider`
- `go_router`
- `cached_network_image`
- `audioplayers`
- `confetti`
- `flutter_animate`

## Cara Menjalankan Project

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk build APK debug:

```bash
flutter build apk --debug
```

APK debug akan berada di:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Setup Firebase Lengkap

Bagian ini menjelaskan setup database Firebase dari nol sampai game bisa membaca puzzle, menyimpan score, dan menampilkan leaderboard.

Project ini memakai:

- Firebase Authentication untuk guest/anonymous login.
- Cloud Firestore sebagai database utama.
- Firebase Storage untuk gambar puzzle RN_ARCHITECT.
- Shared Preferences untuk data lokal ringan.

Repo ini sudah memiliki konfigurasi Firebase:

```text
lib/firebase_options.dart
android/app/google-services.json
firebase.json
```

Firebase project yang sedang terpasang di repo:

```text
projectId: rn-architect
android applicationId: com.example.rn_architect_puzzle_quest
```

Jika kamu memakai Firebase project yang sama, lanjut ke bagian "Aktifkan Firebase Services". Jika ingin memakai project Firebase baru, ikuti bagian berikut.

## Opsi A: Menggunakan Firebase Project Baru

1. Buka Firebase Console.
2. Klik `Add project`.
3. Buat project, contoh nama: `rn-architect`.
4. Masuk ke project Firebase tersebut.
5. Tambahkan app Android.
6. Isi Android package name sesuai project Flutter:

```text
com.example.rn_architect_puzzle_quest
```

7. Download `google-services.json`.
8. Simpan file ke:

```text
android/app/google-services.json
```

9. Jalankan FlutterFire CLI untuk membuat ulang `firebase_options.dart`:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

10. Pilih Firebase project yang benar.
11. Pilih platform minimal `android`. iOS bisa dipilih juga untuk pengembangan masa depan.
12. Pastikan file ini terupdate:

```text
lib/firebase_options.dart
firebase.json
```

## Opsi B: Menggunakan Firebase Project Yang Sudah Ada

Jika kamu tetap memakai konfigurasi yang sudah ada, cukup pastikan file berikut tersedia:

```text
lib/firebase_options.dart
android/app/google-services.json
```

Lalu jalankan:

```bash
flutter pub get
flutter run
```

Jika app gagal connect ke Firebase, jalankan ulang:

```bash
flutterfire configure
```

## Aktifkan Firebase Services

### 1. Authentication Anonymous

App otomatis login sebagai guest saat pertama kali dibuka.

Langkah di Firebase Console:

1. Buka `Authentication`.
2. Klik `Get started` jika belum aktif.
3. Masuk tab `Sign-in method`.
4. Pilih `Anonymous`.
5. Enable.
6. Save.

Setelah aktif, app akan membuat user anonymous otomatis melalui:

```text
lib/services/auth_service.dart
```

Document user akan dibuat otomatis di collection:

```text
users/{uid}
```

Default display name:

```text
Guest Architect
```

### 2. Cloud Firestore Database

Langkah di Firebase Console:

1. Buka `Firestore Database`.
2. Klik `Create database`.
3. Pilih mode `Production mode`.
4. Pilih region terdekat, misalnya `asia-southeast1` jika tersedia.
5. Klik `Enable`.

Setelah database dibuat, buka tab `Rules`, lalu gunakan rules di bawah.

### 3. Firestore Security Rules

Rules ini cocok untuk versi PKL/demo. Puzzle bisa dibaca publik, score leaderboard bisa dibaca publik, tetapi write score/progress hanya untuk user yang sudah login anonymous.

Tempel di Firestore `Rules`:

```js
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() {
      return request.auth != null;
    }

    function isOwner(uid) {
      return signedIn() && request.auth.uid == uid;
    }

    function validDifficulty(value) {
      return value in ['easy', 'medium', 'hard', 'expert'];
    }

    match /users/{uid} {
      allow read: if isOwner(uid);
      allow create, update: if isOwner(uid)
        && request.resource.data.uid == uid;
      allow delete: if false;
    }

    match /puzzles/{puzzleId} {
      allow read: if true;
      allow write: if false;
    }

    match /scores/{scoreId} {
      allow read: if true;
      allow create: if signedIn()
        && request.resource.data.uid == request.auth.uid
        && request.resource.data.displayName is string
        && request.resource.data.puzzleId is string
        && request.resource.data.puzzleTitle is string
        && validDifficulty(request.resource.data.difficulty)
        && request.resource.data.score is int
        && request.resource.data.timeInSeconds is int
        && request.resource.data.moves is int
        && request.resource.data.stars is int
        && request.resource.data.usedHints is int;
      allow update, delete: if false;
    }

    match /user_progress/{progressId} {
      allow get: if signedIn();
      allow list: if false;
      allow create, update: if signedIn()
        && request.resource.data.uid == request.auth.uid
        && request.resource.data.puzzleId is string
        && validDifficulty(request.resource.data.difficulty);
      allow delete: if false;
    }
  }
}
```

Catatan:

- Untuk input puzzle dari Firebase Console, rules di atas tetap aman karena client app tidak boleh menulis collection `puzzles`.
- Tambahkan/edit puzzle langsung dari Firebase Console, atau lewat Admin SDK/server jika nanti aplikasi sudah production.

## Struktur Collection Firestore

### Collection `users`

Document ID:

```text
uid
```

Fields:

```text
uid: string
displayName: string
isGuest: boolean
totalScore: number
completedPuzzle: number
bestTime: number | null
createdAt: timestamp
updatedAt: timestamp
```

Contoh:

```json
{
  "uid": "abc123",
  "displayName": "Guest Architect",
  "isGuest": true,
  "totalScore": 0,
  "completedPuzzle": 0,
  "bestTime": null,
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

Collection ini dibuat otomatis saat anonymous login berhasil.

### Collection `puzzles`

Document ID:

```text
puzzleId
```

Fields:

```text
title: string
category: string
imageUrl: string
thumbnailUrl: string
difficultyAvailable: array<string>
isActive: boolean
order: number
assetKey: string
createdAt: timestamp
```

Field penting:

- `imageUrl`: URL gambar utama dari Firebase Storage.
- `thumbnailUrl`: URL thumbnail. Jika kosong, app memakai `imageUrl`.
- `difficultyAvailable`: isi dengan `easy`, `medium`, `hard`, `expert`.
- `isActive`: hanya puzzle `true` yang tampil.
- `order`: urutan tampil di Puzzle Selection.
- `assetKey`: dipakai sebagai fallback visual jika `imageUrl` kosong.

### Collection `scores`

Document ID:

```text
auto generated
```

Fields:

```text
uid: string
displayName: string
puzzleId: string
puzzleTitle: string
difficulty: string
score: number
timeInSeconds: number
moves: number
stars: number
usedHints: number
completedAt: timestamp
```

Collection ini dibuat otomatis saat pemain menyelesaikan puzzle.

### Collection `user_progress`

Document ID:

```text
uid_puzzleId_difficulty
```

Contoh:

```text
abc123_modern_house_easy
```

Fields:

```text
uid: string
puzzleId: string
difficulty: string
bestScore: number
bestTime: number
bestMoves: number
stars: number
completedCount: number
lastCompletedAt: timestamp
```

Collection ini dibuat/update otomatis saat score tersimpan.

## Membuat Data Puzzle Di Firestore

Game tetap bisa dimainkan tanpa data Firestore karena ada fallback lokal. Tetapi agar puzzle benar-benar berasal dari Firebase, buat collection `puzzles`.

Langkah manual:

1. Buka Firebase Console.
2. Masuk `Firestore Database`.
3. Klik `Start collection`.
4. Collection ID:

```text
puzzles
```

5. Buat document pertama dengan ID:

```text
modern_house
```

6. Tambahkan field sesuai contoh di bawah.

## Contoh Seed Data 6 Puzzle

Gunakan data ini untuk membuat 6 document di collection `puzzles`.

Jika gambar belum siap, isi `imageUrl` dan `thumbnailUrl` dengan string kosong. App akan memakai visual placeholder arsitektur dari `assetKey`.

### `puzzles/modern_house`

```json
{
  "title": "Modern House Concept",
  "category": "Modern House",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 1,
  "assetKey": "modern_house",
  "createdAt": "timestamp"
}
```

### `puzzles/interior_design`

```json
{
  "title": "Warm Interior Studio",
  "category": "Interior Design",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 2,
  "assetKey": "interior_design",
  "createdAt": "timestamp"
}
```

### `puzzles/blueprint_plan`

```json
{
  "title": "Blueprint Master Plan",
  "category": "Blueprint Plan",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 3,
  "assetKey": "blueprint_plan",
  "createdAt": "timestamp"
}
```

### `puzzles/building_facade`

```json
{
  "title": "Facade Elevation",
  "category": "Building Facade",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 4,
  "assetKey": "building_facade",
  "createdAt": "timestamp"
}
```

### `puzzles/minimalist_home`

```json
{
  "title": "Minimalist Home Lines",
  "category": "Minimalist Home",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 5,
  "assetKey": "minimalist_home",
  "createdAt": "timestamp"
}
```

### `puzzles/rn_architect_project`

```json
{
  "title": "RN_ARCHITECT Project",
  "category": "RN_ARCHITECT Project",
  "imageUrl": "",
  "thumbnailUrl": "",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 6,
  "assetKey": "rn_architect_project",
  "createdAt": "timestamp"
}
```

Saat input manual di Firebase Console:

- Untuk `difficultyAvailable`, pilih type `array`, lalu isi item string: `easy`, `medium`, `hard`, `expert`.
- Untuk `isActive`, pilih type `boolean`.
- Untuk `order`, pilih type `number`.
- Untuk `createdAt`, pilih type `timestamp`. Bisa juga dikosongkan karena app tidak bergantung pada field ini untuk membaca puzzle.

## Setup Firebase Storage Untuk Gambar Puzzle

Langkah:

1. Buka Firebase Console.
2. Masuk `Storage`.
3. Klik `Get started`.
4. Pilih lokasi bucket.
5. Upload gambar puzzle.

Rekomendasi struktur folder:

```text
puzzles/
  modern_house/
    full.jpg
    thumb.jpg
  interior_design/
    full.jpg
    thumb.jpg
  blueprint_plan/
    full.jpg
    thumb.jpg
  building_facade/
    full.jpg
    thumb.jpg
  minimalist_home/
    full.jpg
    thumb.jpg
  rn_architect_project/
    full.jpg
    thumb.jpg
```

Rekomendasi gambar:

- Rasio 1:1 lebih ideal untuk puzzle.
- Resolusi minimal 1024x1024.
- Format `jpg`, `jpeg`, atau `png`.
- Jangan terlalu gelap karena gambar akan dipotong menjadi 9, 16, atau 25 piece.

Cara mendapatkan URL:

1. Klik file gambar di Firebase Storage.
2. Buka bagian file details.
3. Copy download URL.
4. Paste ke field Firestore:

```text
imageUrl
thumbnailUrl
```

Contoh document setelah memakai Storage:

```json
{
  "title": "Modern House Concept",
  "category": "Modern House",
  "imageUrl": "https://firebasestorage.googleapis.com/v0/b/PROJECT_ID/o/puzzles%2Fmodern_house%2Ffull.jpg?alt=media&token=...",
  "thumbnailUrl": "https://firebasestorage.googleapis.com/v0/b/PROJECT_ID/o/puzzles%2Fmodern_house%2Fthumb.jpg?alt=media&token=...",
  "difficultyAvailable": ["easy", "medium", "hard", "expert"],
  "isActive": true,
  "order": 1,
  "assetKey": "modern_house",
  "createdAt": "timestamp"
}
```

## Firebase Storage Rules

Karena app hanya membaca gambar puzzle, upload gambar sebaiknya dilakukan dari Firebase Console. Gunakan rules ini untuk demo/PKL:

```js
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    match /puzzles/{allPaths=**} {
      allow read: if true;
      allow write: if false;
    }

    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}
```

Jika nanti ingin upload gambar dari aplikasi admin, jangan membuka write publik. Buat role admin atau gunakan server/Admin SDK.

## Firestore Index Yang Mungkin Dibutuhkan

Query puzzle memakai:

```text
where isActive == true
orderBy order ascending
```

Jika Firestore meminta index, buat composite index:

```text
Collection: puzzles
Fields:
  isActive Ascending
  order Ascending
```

Leaderboard memakai:

```text
scores orderBy score descending limit 50
```

Biasanya index single-field Firestore sudah cukup. Jika Firebase Console memberi link error index, klik link tersebut lalu buat index yang disarankan.

## Alur Data Dalam Aplikasi

### Saat app dibuka

1. `main.dart` menjalankan `Firebase.initializeApp`.
2. `AuthService` melakukan anonymous sign-in.
3. Jika user baru, document dibuat di `users/{uid}`.
4. App masuk ke Splash, lalu Onboarding/Home.

### Saat memilih puzzle

1. `PuzzleService` membaca collection `puzzles`.
2. Jika Firestore kosong/gagal, app memakai fallback lokal dari:

```text
lib/core/constants/fallback_puzzles.dart
```

3. Gambar dibaca dari `imageUrl` atau `thumbnailUrl`.
4. Jika URL kosong/gagal, app memakai visual placeholder dari:

```text
lib/core/widgets/architecture_image_view.dart
```

### Saat game selesai

1. `GameController` menghitung time, moves, hints, score, stars, badge.
2. `ResultScreen` memanggil `ScoreService.submitResult`.
3. Score disimpan ke local storage.
4. Jika Firebase aktif, score juga disimpan ke:

```text
scores/{autoId}
user_progress/{uid_puzzleId_difficulty}
users/{uid}
```

### Saat membuka leaderboard

1. `LeaderboardScreen` membaca `scores` dari Firestore.
2. Jika Firestore kosong/gagal, app memakai local scores.

## Score Formula

Base score:

```text
Easy: 1000
Medium: 2500
Hard: 5000
Expert: 8000
```

Catatan gameplay: semua difficulty sekarang memakai timer maju tanpa batas waktu dan tombol preview tidak dibatasi, supaya pemain tidak dipaksa mengulang ketika puzzle 4x4 sampai 6x6 membutuhkan waktu lebih lama.

Formula:

```text
score = baseScore - (timeInSeconds * timePenalty) - (moves * movePenalty) + bonus
```

Penalty:

```text
Easy: time 1, move 5
Medium: time 2, move 8
Hard: time 3, move 12
Expert: time 4, move 15
```

Bonus:

```text
Selesai tanpa hint: +300
Selesai cepat: +500
Moves sedikit: +300
```

Score minimal adalah 0.

## Checklist Verifikasi Firebase

Setelah setup Firebase, cek ini:

- Anonymous Authentication sudah enabled.
- Firestore Database sudah dibuat.
- Firestore Rules sudah dipublish.
- Storage sudah dibuat.
- Storage Rules sudah dipublish.
- Collection `puzzles` memiliki minimal 1 document aktif.
- Field `difficultyAvailable` berupa array string.
- Field `isActive` bernilai `true`.
- Field `order` berupa number.
- Jika memakai gambar asli, `imageUrl` adalah download URL valid.
- App bisa masuk Home tanpa error.
- Puzzle Selection menampilkan data Firestore.
- Setelah menyelesaikan puzzle, collection `scores` bertambah.
- Document `user_progress` terbuat/update.
- Document `users/{uid}` total score dan completed puzzle bertambah.
- Leaderboard menampilkan score terbaru.

## Troubleshooting Firebase

### App tetap memakai fallback puzzle lokal

Kemungkinan:

- Collection `puzzles` kosong.
- Semua puzzle memiliki `isActive: false`.
- Field `difficultyAvailable` tidak berisi difficulty yang dipilih.
- Firestore rules menolak read.
- Query butuh composite index.

Solusi:

- Pastikan ada document di `puzzles`.
- Set `isActive` ke `true`.
- Isi `difficultyAvailable` dengan `["easy", "medium", "hard", "expert"]`.
- Cek tab `Rules`.
- Jika muncul error index di console, klik link index dari error log.

### Error `PERMISSION_DENIED`

Kemungkinan:

- Authentication Anonymous belum enabled.
- Firestore rules belum dipublish.
- User belum berhasil login.

Solusi:

- Enable Anonymous Sign-in.
- Publish rules.
- Jalankan ulang app.

### Gambar Firebase Storage tidak muncul

Kemungkinan:

- `imageUrl` salah.
- Storage rules menolak read.
- URL bukan download URL.
- File sudah dipindah/dihapus.

Solusi:

- Copy ulang download URL dari Firebase Storage.
- Pastikan rules `allow read: if true` untuk folder `puzzles`.
- Coba buka URL gambar di browser.

### Score tidak masuk leaderboard

Kemungkinan:

- Game belum selesai sampai result screen.
- Firestore rules menolak create score.
- Anonymous auth belum aktif.
- Koneksi Firebase gagal.

Solusi:

- Cek collection `scores`.
- Cek console debug Flutter.
- Pastikan Auth anonymous enabled.
- Pastikan rules `scores` mengizinkan create untuk user login.

### Error index Firestore

Jika muncul error seperti `The query requires an index`, ikuti link yang diberikan Firebase di log. Buat index sesuai rekomendasi.

Minimal index yang mungkin dibutuhkan:

```text
puzzles: isActive Ascending, order Ascending
```

## Rekomendasi Aman Untuk Gambar Puzzle

Jika Firebase Storage meminta upgrade billing/Blaze, gunakan **asset lokal**. Ini paling aman untuk demo PKL karena tidak butuh billing, tidak kena CORS, dan tidak bergantung ke link eksternal.

App sekarang membaca gambar dengan urutan:

1. `imageUrl` dari Firestore jika URL network bisa dimuat.
2. File lokal di `assets/images/` berdasarkan `assetKey`.
3. Placeholder blueprint bawaan jika file lokal tidak ada.

Nama file lokal harus sama dengan `assetKey` di Firestore.

Contoh:

```text
assets/images/modern_house.jpg
assets/images/interior_design.jpg
assets/images/blueprint_plan.jpg
assets/images/building_facade.jpg
assets/images/minimalist_home.jpg
assets/images/rn_architect_project.jpg
```

Format yang didukung:

```text
.jpg
.jpeg
.png
.webp
```

Pastikan file benar-benar sesuai formatnya. Jangan hanya rename file `.avif` menjadi `.png`, karena Flutter bisa gagal membaca gambar dan app akan kembali menampilkan placeholder. Jika gambar berasal dari browser dan formatnya AVIF, convert dulu ke JPG/PNG.

Field Firestore tetap seperti ini:

```text
assetKey: modern_house
imageUrl:
thumbnailUrl:
```

`imageUrl` dan `thumbnailUrl` boleh dikosongkan jika memakai asset lokal.

Setelah menaruh gambar ke `assets/images/`, jalankan:

```bash
flutter pub get
flutter run
```

Jika app sedang berjalan, stop dulu dengan `q`, lalu jalankan ulang. Hot reload kadang belum membaca asset baru.

## Mengganti Gambar RN_ARCHITECT Asli Dengan URL

Upload gambar square atau landscape ke Firebase Storage, lalu isi field berikut pada document `puzzles`:

- `imageUrl`: URL gambar utama untuk puzzle.
- `thumbnailUrl`: URL thumbnail. Jika kosong, app memakai `imageUrl`.

File gambar asli tidak perlu dipotong manual. Game melakukan crop visual per grid dari satu gambar utuh menggunakan widget custom.

## Asset Placeholder

Folder asset sudah disiapkan:

```text
assets/images/
assets/icons/
assets/sounds/
assets/backgrounds/
```

Sound service sudah mencari file berikut jika nanti ditambahkan:

```text
assets/sounds/click.mp3
assets/sounds/drag.mp3
assets/sounds/drop_correct.mp3
assets/sounds/drop_wrong.mp3
assets/sounds/success.mp3
assets/sounds/countdown.mp3
assets/sounds/victory.mp3
```

Jika file audio belum ada, game tetap berjalan karena sound error ditangani dengan fallback silent.

## Verifikasi Project

Sudah dicek dengan:

```bash
flutter analyze
flutter test
flutter build apk --debug
```
