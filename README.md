# DuongTuanKiet
**MSSV:** 2224801030271
## Ứng dụng Nghe Nhạc Offline Flutter – `offline_music_player`

Ứng dụng Flutter nghe nhạc offline từ bộ nhớ thiết bị. App quét nhạc trong máy (MediaStore), hỗ trợ tìm kiếm, sắp xếp/lọc theo nhiều tiêu chí và điều khiển phát nhạc với giao diện tối.

---

## Tính năng chính

### 1) Thư viện nhạc
- Quét bài hát trong máy (MediaStore)
- Tìm kiếm theo: **Title / Artist / Album**
- Sắp xếp theo: **Title / Artist / Album / Date added**
- Lọc theo: **Artist** hoặc **Album**

### 2) Trình phát nhạc
- **Play / Pause**
- **Next / Previous**
- Kéo tua (**Seek**) theo thời gian
- **Shuffle**
- **Repeat**: Off / Repeat one / Repeat all
- Điều chỉnh **Volume**
- Điều chỉnh **Speed**

### 3) Trải nghiệm người dùng
- **Mini Player** hiển thị khi đang phát
- Màn hình **Now Playing**
- **Favorites** (lưu bài yêu thích)
- **Playlists** (tạo/xóa, thêm/xóa bài)
- **Recently Played** (lịch sử nghe gần đây)

---

## Công nghệ sử dụng
- **Flutter / Dart**
- **provider** (quản lý trạng thái)
- **just_audio** (audio engine)
- **on_audio_query** (đọc nhạc từ thiết bị)
- **shared_preferences** (lưu favorites/recent/playlist/cài đặt)
- **permission_handler** (xin quyền truy cập nhạc)

---

## Screenshots

### 1) Tìm kiếm + lọc + lọc theo album
![](Screenshots/timkiem.png)  
![](Screenshots/loc.png)  
![](Screenshots/loctheoalbum.png)

### 2) Phát nhạc + âm lượng + tốc độ phát
![](Screenshots/phatnhac.png)

### 3) Yêu thích + lịch sử phát
![](Screenshots/yeuthich.png)  
![](Screenshots/lichsuphatnhac.png)

---

## Cách chạy project
1. Cài Flutter và Android Studio
2. Trong thư mục project chạy:
   ```bash
   flutter pub get
   flutter run
