# Công cụ cần cài trên máy (Windows)

Phiên bản ghi lại ngày 15/12/2026 trên máy đang làm dự án. Cài bản mới hơn thường vẫn được. Lệnh dùng `winget` (có sẵn trên Windows 11).

| Công cụ | Phiên bản đang dùng | Dùng để | Lệnh cài |
|---|---|---|---|
| Git | 2.56.0 | Quản lý code, push để build | `winget install --id Git.Git -e` |
| GitHub CLI (`gh`) | 2.106.1 | Theo dõi build, tải IPA | `winget install --id GitHub.cli -e`, sau đó `gh auth login` |
| Python | 3.12.10 | Chạy script nội dung (`build_content.py`, `build_grammar.py`…) | `winget install --id Python.Python.3.12 -e` |
| ffmpeg | 9.0.2 (bản full của gyan.dev) | `make_audio.py` đổi WAV sang M4A | `winget install --id Gyan.FFmpeg -e` |
| Kokoro TTS (venv riêng) | `kokoro-onnx` 0.6.1, `onnxruntime` 1.32.0, `soundfile` 0.14.0, `numpy` 2.5.5 | Thu giọng đọc | xem mục dưới |
| Mô hình Kokoro | `kokoro-v1.0.onnx` (~325 MB), `voices-v1.0.bin` (~28 MB) | Giọng `af_heart`, `en-us` | xem mục dưới |
| Node.js / npm | 24.22.1 / 11.19.1 | Chỉ cho dự án video HyperFrames | `winget install --id OpenJS.NodeJS.LTS -e` |
| HyperFrames CLI | 0.10.43 (gọi qua `npx`) | Dựng video giới thiệu trong `video/` | không cần cài, `npm run dev` sẽ tự tải |
| Microsoft Edge | có sẵn trong Windows | Chụp mockup HTML ra PNG (`msedge --headless --screenshot`) | có sẵn |
| iTunes + iCloud (bản tải từ trang Apple) | — | Driver để Sideloadly nhận iPhone | tải từ apple.com, **không** dùng bản Microsoft Store |
| Sideloadly | — | Ký và cài IPA lên iPhone bằng Apple ID miễn phí | tải từ https://sideloadly.io |
| Claude (ứng dụng desktop, tab Code) | — | Làm việc với Claude | tải từ claude.ai/download |

**Không cần cài trên máy:**
- Xcode và XcodeGen chạy trên máy Mac của GitHub Actions (`brew install xcodegen` trong workflow).
- Không có trình biên dịch Swift cho Windows trong quy trình này.

## Cài Kokoro để thu giọng đọc

```powershell
python -m venv "$env:USERPROFILE\.venvs\kokoro"
& "$env:USERPROFILE\.venvs\kokoro\Scripts\python.exe" -m pip install kokoro-onnx==0.6.1 soundfile==0.14.0
New-Item -ItemType Directory -Force "$env:USERPROFILE\.venvs\kokoro\models"
```

Tải 2 file mô hình vào thư mục `models` ở trên. Đây là bản phát hành `model-files-v1.0` của dự án mã nguồn mở kokoro-onnx:
- https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
- https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin

Chạy thu giọng đọc. Nếu tên người dùng Windows khác `Soobi` thì đổi đường dẫn:

```powershell
& "$env:USERPROFILE\.venvs\kokoro\Scripts\python.exe" data/tools/make_audio.py --models "$env:USERPROFILE\.venvs\kokoro\models"
```

## Kiểm tra nhanh sau khi cài

```powershell
git --version
gh --version
python --version
ffmpeg -version
python -I data/tools/build_content.py
python -I data/tools/build_grammar.py
```
