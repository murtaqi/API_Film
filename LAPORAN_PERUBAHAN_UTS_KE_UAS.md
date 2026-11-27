# Laporan Perubahan Project UTS ke UAS — Layar Ghibli

Dokumen ini merangkum seluruh pengembangan yang dilakukan untuk melanjutkan project **UTS** (*Layar Ghibli*) menjadi project **UAS**.

## Ringkasan Perubahan (UTS → UAS)

| Aspek | Versi UTS | Versi UAS |
| :--- | :--- | :--- |
| **Navigasi & Halaman** | 2 halaman (`CatalogPage`, `DetailPage`) tanpa navigasi bawah | **4 halaman** terintegrasi dalam `HomeShell` (`NavigationBar`): **Katalog**, **Jelajah**, **Watchlist & Notifikasi**, serta **Detail Film** |
| **Endpoint API Dinamis** | 1 endpoint: `/films` | **3 endpoint dinamis**: `/films`, `/people` (karakter), dan `/locations` (lokasi) |
| **Informasi Tambahan** | Informasi film (judul, sutradara, produser, tahun, durasi, skor, sinopsis) | Ditambah informasi **karakter** (gender, usia, warna mata, warna rambut, film terkait), **lokasi** (iklim, medan, permukaan air, film terkait), serta status watchlist/catatan pribadi |
| **Fitur Interaktif** | Cari, filter sutradara, urutkan film, muat ulang | Ditambah **Watchlist/Favorit**, **Tandai Sudah Ditonton**, **Catatan Pribadi per Film**, **Filter Karakter & Lokasi**, dan **Pengingat Nonton** |
| **Sistem Notifikasi** | Belum ada | **NotificationService** dengan pengingat jadwal nonton (timer), rekomendasi film dinamis otomatis/manual, badge notifikasi belum dibaca, live banner alert (`SnackBar`), serta riwayat notifikasi |

---

## Rincian File Baru & Perubahan

### 1. Model & Service Baru
- [explore_models.dart](file:///c:/Users/murta/StudioProjects/uts/lib/models/explore_models.dart): Model `GhibliCharacter` dan `GhibliLocation` dengan `fromJson` untuk parsing dinamis dari API `/people` dan `/locations`.
- [app_notification.dart](file:///c:/Users/murta/StudioProjects/uts/lib/models/app_notification.dart): Model `AppNotification` dan enum `NotificationKind` (`reminder`, `recommendation`, `info`).
- [movie_service.dart](file:///c:/Users/murta/StudioProjects/uts/lib/services/movie_service.dart): Ditambahkan `fetchCharacters()` dan `fetchLocations()` menggunakan helper `_fetchList` yang seragam.
- [watchlist_service.dart](file:///c:/Users/murta/StudioProjects/uts/lib/services/watchlist_service.dart): Pengelolaan daftar film favorit/watchlist, status sudah ditonton, dan catatan pribadi.
- [notification_service.dart](file:///c:/Users/murta/StudioProjects/uts/lib/services/notification_service.dart): Penjadwalan pengingat nonton (`Timer`), generator rekomendasi film dinamis, live alert stream, dan riwayat notifikasi.

### 2. Halaman & Widget Baru
- [home_shell.dart](file:///c:/Users/murta/StudioProjects/uts/lib/screens/home_shell.dart): Shell navigasi utama dengan `NavigationBar` (Katalog, Jelajah, Watchlist), badge notifikasi, dan listener live alert.
- [explore_page.dart](file:///c:/Users/murta/StudioProjects/uts/lib/screens/explore_page.dart): Halaman **Jelajah Dunia Ghibli** dinamis dengan tab *Karakter* dan *Lokasi*, pencarian, filter chip dinamis, pull-to-refresh, dan bottom sheet detail beserta film terkait.
- [watchlist_page.dart](file:///c:/Users/murta/StudioProjects/uts/lib/screens/watchlist_page.dart): Halaman **Watchlist & Notifikasi** berisi statistik ringkas, pengelolaan daftar simpanan, catatan pribadi, pengaturan pengingat, kontrol rekomendasi otomatis, dan riwayat notifikasi.
- [reminder_sheet.dart](file:///c:/Users/murta/StudioProjects/uts/lib/widgets/reminder_sheet.dart): Bottom sheet pemilihan jadwal pengingat nonton (5 detik untuk demo cepat, 1 menit, 15 menit, 1 jam, serta opsi batal).

### 3. Pembaruan Halaman UTS
- [main.dart](file:///c:/Users/murta/StudioProjects/uts/lib/main.dart): Mengarahkan `home` ke `HomeShell`.
- [catalog_page.dart](file:///c:/Users/murta/StudioProjects/uts/lib/screens/catalog_page.dart): Menambahkan tombol bookmark cepat pada setiap kartu film dan ikon lonceng notifikasi di `AppBar`.
- [detail_page.dart](file:///c:/Users/murta/StudioProjects/uts/lib/screens/detail_page.dart): Menambahkan tombol simpan watchlist, toggle sudah ditonton, dan tombol *Ingatkan Nonton*.

### 4. Pengujian Otomatis
- [uas_test.dart](file:///c:/Users/murta/StudioProjects/uts/test/uas_test.dart): Pengujian unit dan widget untuk parsing 3 endpoint API, `WatchlistService`, `NotificationService`, serta navigasi antarhalaman pada `HomeShell`.
