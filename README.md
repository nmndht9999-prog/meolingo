# MeoLingo (iOS)

App học tiếng Anh viết bằng SwiftUI. File `.ipa` được build trên máy macOS của GitHub Actions,
sau đó cài lên iPhone từ Windows bằng Sideloadly và Apple ID miễn phí.

## Cấu trúc

| Đường dẫn | Vai trò |
|---|---|
| `project.yml` | Cấu hình dự án cho XcodeGen (tạo file `.xcodeproj` trên máy build) |
| `EnglishApp/App`, `Core` | Điểm khởi động app, màu sắc, dữ liệu, lưu tiến độ, phát âm và chấm điểm nói |
| `EnglishApp/Features/` | Các màn hình: Home, Learning Path, bài học (Thẻ từ, Luyện tập, Nghe chép, Luyện nói), Thẻ từ, Learning Tree, Khu vườn, Mini Game, Bài kiểm tra trình độ |
| `EnglishApp/Resources/content.json` | Nội dung bài học (tạo từ `data/content/*.txt`) |
| `data/content/a1-*.txt` | Nội dung A1 viết tay (900 từ, 27 chủ đề, 114 bài): phiên âm, nghĩa, ví dụ |
| `data/tools/build_content.py` | Kiểm tra từ với danh sách Oxford rồi xuất `content.json` |
| `EnglishApp/Resources/Audio/` | Giọng đọc thu sẵn (giọng nữ Mỹ `us-*` và Anh `uk-*`) cho mọi từ và câu ví dụ |
| `data/tools/make_audio.py` | Tạo giọng đọc thu sẵn bằng Kokoro (miễn phí, chạy trên máy) |
| `EnglishAppUITests/`, `.github/workflows/record-demo.yml` | UI test tự bấm qua app trên iPhone ảo và quay màn hình để làm video giới thiệu |
| `design/` | Bản thiết kế giao diện (HTML + ảnh PNG) |
| `.github/workflows/build-ipa.yml` | Quy trình build ra `EnglishApp.ipa` (chưa ký) |

## Thêm nội dung bài học

Sửa hoặc thêm file trong `data/content/` (mỗi dòng một từ: `en | IPA | loại từ | nghĩa | ví dụ | nghĩa ví dụ | emoji`), rồi chạy:

```powershell
python -P data/tools/build_content.py
```

Script báo lỗi nếu từ không có trong Oxford 3000/5000 hoặc cao hơn trình độ đang dạy.

Sau đó tạo giọng đọc cho các từ và câu mới (file đã có thì giữ nguyên):

```powershell
C:/Users/Soobi/.venvs/kokoro/Scripts/python.exe data/tools/make_audio.py --models C:/Users/Soobi/.venvs/kokoro/models
```

Cần Python có `kokoro-onnx` và `soundfile`, hai file mô hình Kokoro (`kokoro-v1.0.onnx`, `voices-v1.0.bin`) và ffmpeg. Từ hoặc câu chưa có file thu sẵn (ví dụ thẻ người dùng tự thêm) sẽ đọc bằng giọng iPhone.

## 1. Đưa code lên GitHub (làm một lần)

1. Vào https://github.com/new, tạo repo mới (ví dụ `english-app`). Chọn **Private** nếu muốn, không tick thêm README.
2. Mở PowerShell trong thư mục này và chạy:

```powershell
git init -b main
git add .
git commit -m "MeoLingo bản đầu tiên"
git remote add origin https://github.com/<tên-tài-khoản>/english-app.git
git push -u origin main
```

## 2. Lấy file IPA

1. Vào repo trên GitHub → tab **Actions** → chọn lần chạy **Build IPA** mới nhất.
2. Đợi chạy xong (dấu tích xanh, khoảng 3–6 phút).
3. Kéo xuống mục **Artifacts**, tải `EnglishApp-ipa` (file zip) và giải nén ra `EnglishApp.ipa`.

Mỗi lần push code mới lên nhánh `main`, GitHub sẽ tự build lại. Cũng có thể bấm **Run workflow** để build thủ công.

## 3. Cài lên iPhone bằng Sideloadly (Windows)

1. Cài **iTunes** và **iCloud** bản tải từ trang Apple (không dùng bản Microsoft Store) — Sideloadly cần driver của chúng.
2. Tải Sideloadly tại https://sideloadly.io và cài đặt.
3. Cắm iPhone vào máy tính bằng cáp, bấm **Tin cậy** (Trust) trên iPhone.
4. Mở Sideloadly, kéo `EnglishApp.ipa` vào, nhập Apple ID, bấm **Start**. Nhập mật khẩu Apple ID khi được hỏi
   (nên dùng một Apple ID phụ nếu bạn ngại).
5. Trên iPhone: **Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị** → chọn Apple ID của bạn → **Tin cậy**.
6. Với iOS 16 trở lên: bật **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển** (Developer Mode), iPhone sẽ khởi động lại.

**Lưu ý với Apple ID miễn phí:** app hết hạn sau 7 ngày. Chỉ cần cài lại bằng Sideloadly là dùng tiếp, dữ liệu trong app vẫn giữ.
Mỗi Apple ID miễn phí được cài tối đa 3 app tự ký cùng lúc.
