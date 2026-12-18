# MeoLingo – hướng dẫn cho Claude

Đọc [BANGIAO.md](BANGIAO.md) trước khi làm bất cứ việc gì: mục tiêu, cấu trúc, cách build, hiện trạng, quyết định đã chốt.

## Quy tắc bắt buộc
- Trả lời chủ dự án bằng **tiếng Việt**.
- Không có Mac và trình biên dịch Swift trên máy. Lỗi biên dịch chỉ thấy khi GitHub Actions build. Đọc kỹ code Swift trước khi push.
- Tính năng lớn: làm mockup (`design/*.html` + PNG) hoặc trang duyệt nội dung, **chờ duyệt rồi mới build**.
- Build IPA = `git push origin main`. **Không** bấm thêm `workflow_dispatch` (hai lần chạy hủy nhau).
- Nội dung tự viết: chỉ lấy từ + cấp độ từ Oxford, không chép định nghĩa. Chính tả Anh, phiên âm và giọng đọc Mỹ.
- Từ nhiều nghĩa gộp vào **một thẻ**. Trường IPA chỉ ghi một phiên âm. Câu ví dụ chứa nguyên dạng từ.
- Sửa nội dung xong luôn chạy `python -I data/tools/build_content.py` / `build_grammar.py`, rồi `make_audio.py` cho câu mới.
- Riêng tư:
  - không đưa tên, email chủ dự án ra dịch vụ ngoài;
  - repo **public** từ 18/12/2026 (máy Mac build miễn phí); không commit danh sách từ Oxford/EVP (`data/oxford-words.json`, `data/evp-words.json`, `data/evp-c2-words.json`, đã .gitignore, chỉ giữ trên máy);
  - không commit `data/oxford-source/`;
  - không commit bí mật.
- Không nhập mật khẩu hộ. Không tiêu credit trả phí khi chưa hỏi. Tải file về phải xin phép.
- Commit message tiếng Việt, kết thúc bằng `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Gửi bản build: kiểm tra IPA, chép vào `%USERPROFILE%\Downloads\MeoLingo.ipa`, gửi file và báo bằng tiếng Việt.
- `AppStore.unlockAll = true` là chủ ý (mở hết cho bạn bè). Đừng đổi khi chưa được yêu cầu.
- Video giới thiệu phải quay app thật, không dùng ảnh mockup.

## Lệnh hay dùng
```powershell
python -I data/tools/build_content.py
python -I data/tools/vocab_coverage.py B1
python -I data/tools/build_grammar.py
& "$env:USERPROFILE\.venvs\kokoro\Scripts\python.exe" data/tools/make_audio.py --models "$env:USERPROFILE\.venvs\kokoro\models"   # cần ffmpeg trong PATH
& "C:/Program Files/GitHub CLI/gh.exe" run list -R truongbuom02-cyber/meolingo -L 2
```
