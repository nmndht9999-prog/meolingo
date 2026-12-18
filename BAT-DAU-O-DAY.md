# MeoLingo – Bắt đầu ở đây (bàn giao 18/12/2026)

Gửi người nhận tiếp dự án và Claude Code của họ. Đọc file này trước, sau đó đọc [BANGIAO.md](BANGIAO.md) (tài liệu đầy đủ) và [CLAUDE.md](CLAUDE.md) (quy tắc bắt buộc).

## App là gì
MeoLingo: app học tiếng Anh cho người Việt trên iPhone (SwiftUI). 7.090 từ (Oxford 3000/5000 + Cambridge EVP, A1–C2), 68 bài ngữ pháp, Đọc & Viết, luyện nói chấm phát âm, giọng đọc có sẵn. Build file `.ipa` trên GitHub Actions (không cần Mac), cài bằng Sideloadly.

## Bước 1. Quyền vào repo
- Repo **public**: `nmndht9999-prog/meolingo` (lịch sử viết lại 18/12/2026: bản sao cũ phải clone lại).
- 3 file danh sách từ (`data/oxford-words.json`, `data/evp-words.json`, `data/evp-c2-words.json`) **không có trên GitHub** vì bản quyền. Xin chủ dự án rồi chép vào `data/`. Thiếu chúng thì app vẫn build được, chỉ không chạy được script kiểm tra nội dung.
- Chủ repo vào GitHub → repo → **Settings → Collaborators → Add people**, mời tài khoản GitHub của bạn. Bạn chấp nhận lời mời trong email.
- Lưu ý: số phút build được tính vào **tài khoản chủ repo**. Mỗi lần build IPA khoảng 1 phút máy Mac (tính 10 phút miễn phí). Gói miễn phí 2.000 phút/tháng.

## Bước 2. Cài công cụ (Windows)
Xem chi tiết trong [ban-giao-claude/CONG-CU-CAN-CAI.md](ban-giao-claude/CONG-CU-CAN-CAI.md). Tối thiểu:
```powershell
winget install --id Git.Git -e
winget install --id GitHub.cli -e
winget install --id Python.Python.3.13 -e
gh auth login
```
Giọng đọc (chỉ cần khi thêm từ mới): Kokoro + ffmpeg, xem file trên.

## Bước 3. Lấy code
- **Cách gọn nhất:** `git clone https://github.com/nmndht9999-prog/meolingo.git` (có đủ code, nội dung, giọng đọc; trừ 3 file danh sách từ).
- Nếu bạn nhận được file zip thư mục dự án: giải nén, mở PowerShell trong thư mục đó rồi chạy
  ```powershell
  git init; git remote add origin https://github.com/nmndht9999-prog/meolingo.git; git fetch origin; git reset --mixed origin/main
  ```
  để nối với GitHub (zip không kèm thư mục `.git`).
- Thư mục `video/`, `video-pastel/` (video giới thiệu) và `anh-man-hinh/` (ảnh chụp app) chỉ có trong zip, không có trên GitHub.
- `data/oxford-source/` (PDF gốc của Oxford) **không** được chia sẻ vì bản quyền; chỉ cần khi tạo lại `data/oxford-words.json` (đã có sẵn).

## Bước 4. Thiết lập Claude Code
- Mở Claude Code trong thư mục dự án: Claude tự đọc `CLAUDE.md`.
- Chép bộ nhớ dự án: thư mục [ban-giao-claude/memory/](ban-giao-claude/memory/) vào `~/.claude/projects/<tên-thư-mục>/memory/` (cách đặt tên ở [ban-giao-claude/README.md](ban-giao-claude/README.md)).
- Nói với Claude: *"Đọc BAT-DAU-O-DAY.md và BANGIAO.md rồi tiếp tục dự án."*

## Bước 5. Build và cài
- Build: `git push origin main` → GitHub Actions tự build (workflow `Build IPA`).
- Tải IPA: `gh run download <RUN_ID> -R nmndht9999-prog/meolingo -D <thư mục trống>`.
- Cài lên iPhone bằng Sideloadly + Apple ID miễn phí (hết hạn sau 7 ngày, cài lại là dùng tiếp).
- Kiểm thử: `gh workflow run unit-tests.yml` (logic), `gh workflow run diag.yml` (UI, có ảnh chụp thật). Không dựa vào video quay màn hình (xem BANGIAO).

## Đang làm dở / việc tiếp theo
- Không có code dở dang. Bản mới nhất build và kiểm thử đạt.
- **Khóa TOEIC** đã có ý tưởng (BANGIAO mục 6 "Đang dở"), **chưa duyệt**: làm mockup trước, chủ dự án duyệt rồi mới build.
- Chưa chạy thử trên iPhone thật (nhất là chấm phát âm).

## Quy trình bàn giao lại cho chủ dự án
Cả hai dùng chung repo `nmndht9999-prog/meolingo`, nên bàn giao chủ yếu là **đẩy hết lên repo**, không gửi cả thư mục qua lại.

**Người đang làm (collaborator) trước khi bàn giao:**
1. Đẩy hết code: `git status` không còn gì chưa commit, rồi `git push origin main`.
2. Chờ bản build cuối thành công (tab Actions, dấu tích xanh).
3. Cập nhật `BANGIAO.md` (mục Hiện trạng, Việc dở dang, Quyết định đã chốt nếu có đổi), commit và đẩy lên.
4. Gửi riêng cho chủ dự án những gì không có trên GitHub, nếu có thay đổi:
   - 3 file danh sách từ trong `data/` (`oxford-words.json`, `evp-words.json`, `evp-c2-words.json`);
   - bộ nhớ Claude (`~/.claude/projects/<thư-mục-dự-án>/memory/`), hoặc chép vào `ban-giao-claude/memory/` rồi đẩy lên;
   - không gửi mật khẩu, token qua repo.
5. Nhắn chủ dự án một dòng: "Đã đẩy xong, build #… chạy tốt, xem BANGIAO mục Hiện trạng."

**Chủ dự án nhận bàn giao:** `git pull` trong thư mục dự án (hoặc bảo Claude "lấy bản mới", Claude kéo về, đọc `BANGIAO.md`, kiểm tra build). Muốn thôi cho người khác sửa: gỡ quyền ở Settings → Collaborators.

**Thống nhất khi làm chung:**
- Không cùng lúc sửa trên `main`. Ai đang làm thì báo người kia, hoặc làm ở nhánh riêng rồi gộp.
- Không đẩy 3 file danh sách từ và PDF Oxford lên repo (đã chặn bằng `.gitignore`), vì repo public.

## Quy tắc quan trọng nhất (chi tiết trong CLAUDE.md)
- Trả lời chủ dự án bằng tiếng Việt.
- Nội dung phải có nguồn chính thống (Oxford, Cambridge EVP/EGP, ETS…); chỉ lấy danh sách từ/cấp độ, tự viết nghĩa và ví dụ.
- Repo public: không commit 3 file danh sách từ, không commit `data/oxford-source/`; không commit bí mật; không nhập mật khẩu hộ; không tiêu tiền khi chưa hỏi.
- Tính năng lớn: mockup trước, chờ duyệt.
