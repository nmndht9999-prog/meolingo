# BÀN GIAO DỰ ÁN MEOLINGO

> Tài liệu này để một tài khoản Claude mới (hoặc người khác) tiếp tục dự án mà không cần đọc lại lịch sử trò chuyện.
> Cập nhật: 18/12/2026. Thiết lập Claude đi kèm nằm trong thư mục [`ban-giao-claude/`](ban-giao-claude/).

---

## 1. Mục tiêu dự án

**MeoLingo** là app học tiếng Anh cho người Việt, chạy trên iPhone (SwiftUI, iOS 16+), dùng cá nhân và chia sẻ cho bạn bè.

- Chủ dự án dùng **Windows, không có máy Mac**. Không biên dịch Swift trên máy được.
- File cài `.ipa` được build **không ký** trên máy macOS của GitHub Actions. Sau đó cài lên iPhone bằng **Sideloadly** với **Apple ID miễn phí**:
  - app hết hạn sau 7 ngày, cài lại là dùng tiếp, dữ liệu vẫn giữ;
  - mỗi Apple ID được tối đa 3 app tự ký.
- Từ vựng theo **Oxford 3000/5000** (chỉ lấy từ + cấp độ CEFR). Toàn bộ nghĩa tiếng Việt, ví dụ, emoji và giải thích ngữ pháp là **do MeoLingo tự viết**.
- Repo GitHub **public** từ 18/12/2026: `nmndht9999-prog/meolingo`, nhánh `main`. Lý do: repo private hết phút máy Mac miễn phí, repo public build không tốn phút. Bản lưu private đủ lịch sử: `nmndht9999-prog/meolingo-private` (không push vào). Repo `truongbuom02-cyber/meolingo` là của chủ cũ, không dùng nữa. Lịch sử đã viết lại ngày 18/12: bản sao clone trước ngày này phải **clone lại**, không `git pull` được.
- Danh sách từ Oxford và Cambridge EVP (`data/oxford-words.json`, `data/evp-words.json`, `data/evp-c2-words.json`, `data/evp-phrasal-verbs.json`) có bản quyền nên **không có trên repo** (đã gỡ khỏi cả lịch sử, thêm vào `.gitignore`). `build_content.py` và `vocab_coverage.py` cần 3 file này: xin chủ dự án, chép vào thư mục `data/`.

## 2. Các chức năng

| Khu vực | Chức năng |
|---|---|
| Bố cục | 4 tab: **Trang chủ / Khóa học / Ôn tập / Cá nhân**, mỗi chức năng chỉ ở một chỗ. Một màu xanh chủ đạo trên nền trắng (bản 16/12/2026, mockup `design/redesign-mockup.png`) |
| Trang chủ | Tiếp tục bài đang học, chuỗi ngày học, số thẻ cần ôn, số câu sai |
| Khóa học | Nút chuyển **CEFR / TOEIC / IELTS**. CEFR: 6 khóa A1→C2 hiện rõ; vào một khóa có **Từ vựng / Ngữ pháp / Đọc & Viết / Kiểm tra**, lọc, tìm kiếm. TOEIC và IELTS đang là chỗ "sắp có": thêm nội dung thì bật `CourseProgram.isAvailable` trong `Features/Courses/CoursesView.swift` |
| Bài học từ vựng (LessonSheet) | 4 bước: Thẻ từ (Flashcard) → Luyện tập (trắc nghiệm, mỗi câu chỉ một đáp án đúng theo nghĩa) → Nghe chép (Dictation) → Luyện nói (chấm phát âm) |
| Ngữ pháp | 68 bài A1–C2. Mỗi bài có giải thích, công thức, ví dụ có giọng đọc, lỗi hay gặp, 10 câu bài tập (4 chọn, 3 điền, 3 xếp câu); đạt 80% là hoàn thành. Có **Bảng 12 thì**, mỗi thì nối tới bài học tương ứng |
| Luyện nói | Nhận dạng giọng nói ngay trên máy (SFSpeechRecognizer), chấm theo tiêu chí kiểu Cambridge (độ rõ, trọng âm, số âm tiết…) |
| Ôn tập | Ôn thẻ đến hạn (lặp lại ngắt quãng), **Sổ câu sai**, Kho thẻ từ (theo chủ đề, thẻ tự thêm, yêu thích), 4 trò chơi + thử thách hôm nay |
| Xem lại câu sai | Sau Luyện tập, Nghe chép, Ngữ pháp: liệt kê từng câu sai (bạn trả lời gì, đáp án, giải thích), nút làm lại câu sai. Câu sai lưu vào Sổ câu sai đến khi làm lại đúng |
| Cá nhân | Chuỗi ngày học (đã bỏ Cây học tập theo yêu cầu chủ dự án), 7 ngày qua, kết quả học, huy hiệu, cài đặt giọng đọc |
| Bài kiểm tra trình độ | 10 câu từ vựng, 10 nghe, 10 nói và 1 bài đọc hiểu, đạt 80% để lên cấp; kết quả có điểm riêng từng kỹ năng |
| Giọng đọc | Mọi từ, câu ví dụ, câu ngữ pháp có **bản thu sẵn giọng nữ Mỹ** (Kokoro). Câu không có bản thu (thẻ tự thêm) thì đọc bằng giọng iPhone |
| Chế độ demo | Dữ liệu mẫu và UI test để quay video giới thiệu trên iPhone ảo |

**Khóa trình độ:** thiết kế là phải học xong 100% bài và đạt ≥80% bài kiểm tra mới mở cấp sau. Hiện `AppStore.unlockAll = true` (mở hết cho bạn bè trải nghiệm). Muốn khóa lại thì đặt `false`, **không viết lại logic khóa**.

## 3. Cấu trúc code

| Đường dẫn | Vai trò |
|---|---|
| `project.yml` | Cấu hình XcodeGen (máy build tạo `.xcodeproj` từ file này). Bundle id `com.englishapp.learn`, iOS 16.0 |
| `EnglishApp/App/MeoLingoApp.swift` | Điểm khởi động app |
| `EnglishApp/Core/AppStore.swift` | Kho trạng thái trung tâm: nạp `content.json` và `grammar.json`, tiến độ, khóa/mở, huy hiệu, `unlockAll` |
| `EnglishApp/Core/Models.swift` | Kiểu dữ liệu (Word, Topic, Lesson, LevelInfo, UserProgress có bộ giải mã chịu lỗi) |
| `EnglishApp/Core/Grammar.swift` | Kiểu dữ liệu ngữ pháp (GrammarBundle, GrammarLesson, GrammarExercise, TenseInfo…) |
| `EnglishApp/Core/Speech.swift` | Phát giọng thu sẵn theo đúng câu chữ (tra `Audio/index.json`), dự phòng giọng iPhone; ghi âm và nhận dạng |
| `EnglishApp/Core/PronunciationAssessment.swift` | Chấm phát âm (đếm âm tiết từ IPA, trọng âm, tiêu chí) |
| `EnglishApp/Core/Components.swift`, `Theme.swift`, `ToastWindow.swift`, `Demo.swift` | Thành phần giao diện dùng chung, màu sắc, thông báo nổi, dữ liệu demo |
| `EnglishApp/Features/...` | Các màn hình: `Home`, `Courses` (tab Khóa học, trang khóa), `Path` (LessonSheet, TopicDetail), `Study` (Flashcard, Practice, Dictation, Speaking, Quiz), `Grammar`, `Review` (tab Ôn tập, Sổ câu sai), `Cards` (Kho thẻ từ), `Games` (GamesSection, LevelTest), `Profile` (tab Cá nhân) |
| `EnglishApp/Resources/content.json` | Nội dung từ vựng (**sinh tự động**, đừng sửa tay) |
| `EnglishApp/Resources/grammar.json` | Nội dung ngữ pháp (**sinh tự động**) |
| `EnglishApp/Resources/Audio/` | `us-NNNN.m4a` + `index.json` (câu chữ → mã file). Thêm vào app dạng *folder reference* |
| `EnglishAppUITests/DemoRecordingTests.swift` | UI test tự bấm qua app để quay video |
| `data/oxford-words.json` | Danh sách từ Oxford (từ, từ loại, cấp độ) đã trích ra từ PDF |
| `data/oxford-source/` | PDF gốc Oxford, **bị .gitignore, không bao giờ đẩy lên GitHub** |
| `data/content/a1-*.txt`, `a2-*.txt` | Nội dung từ vựng viết tay |
| `data/tools/build_content.py` | Kiểm tra từ với Oxford rồi xuất `content.json` |
| `data/tools/build_grammar.py`, `grammar_lib.py`, `grammar_a2.py`…`grammar_c2.py` | Nội dung ngữ pháp và trình kiểm tra, xuất `grammar.json` |
| `data/tools/make_audio.py` | Thu giọng đọc bằng Kokoro cho mọi câu chưa có file |
| `data/tools/vocab_coverage.py` | Liệt kê từ Oxford của một cấp chưa được dạy |
| `data/tools/parse_oxford.py` | Trích `oxford-words.json` từ PDF (đã chạy xong, chỉ dùng lại nếu cần) |
| `design/` | Mockup HTML + PNG từng màn hình, trang duyệt nội dung ngữ pháp `grammar-content.html` |
| `.github/workflows/build-ipa.yml` | Build IPA mỗi lần push lên `main` |
| `.github/workflows/record-demo.yml` | Chạy UI test trên iPhone ảo và quay màn hình (chạy tay) |
| `video/`, `video-pastel/` | Hai dự án video giới thiệu bằng HyperFrames (**chưa commit**, xem mục 9) |

### Định dạng nội dung từ vựng (`data/content/*.txt`)

```
@level A2
@topic a2-people | People & Relationships | Con người & các mối quan hệ | 👫 | D9468A
@lesson Life events | Những dấu mốc cuộc đời
từ | /IPA Mỹ/ | từ loại | nghĩa tiếng Việt | câu ví dụ | dịch câu ví dụ | emoji
```

- Đúng 7 trường, không có dấu `|` trong nội dung.
- Mã từ = cách viết viết thường, nên **một cách viết chỉ có một thẻ**. Từ nhiều nghĩa thì gộp nghĩa vào một thẻ.
- Trường IPA chỉ ghi **một** phiên âm, vì phần chấm phát âm đếm âm tiết từ trường này.
- Câu ví dụ nên chứa **nguyên dạng** từ (không chia động từ, không số nhiều) để app làm được câu điền từ.

## 4. Công nghệ và phiên bản

| Thành phần | Phiên bản |
|---|---|
| Swift / SwiftUI | Swift 5 (`SWIFT_VERSION 5.0`), iOS deployment target 16.0 |
| Máy build | GitHub Actions `macos-15-intel`, Xcode mặc định của máy đó, XcodeGen (brew) |
| Python (máy Windows) | 3.12.10 |
| Kokoro TTS | `kokoro-onnx` 0.6.1, `onnxruntime` 1.32.0, `soundfile` 0.14.0, `numpy` 2.5.5, trong venv `C:/Users/Soobi/.venvs/kokoro`; mô hình `kokoro-v1.0.onnx` + `voices-v1.0.bin` trong `C:/Users/Soobi/.venvs/kokoro/models`; giọng `af_heart`, `en-us` |
| ffmpeg | 9.0.2 (winget `Gyan.FFmpeg`) |
| Git | 2.56.0 |
| GitHub CLI | 2.106.1 (`C:/Program Files/GitHub CLI/gh.exe`) |
| Node.js / npm | 24.22.1 / 11.19.1 (chỉ cho dự án video HyperFrames, `hyperframes@0.10.43`) |
| Microsoft Edge | dùng chế độ headless để chụp mockup HTML thành PNG |

Danh sách cài đặt chi tiết kèm lệnh: [`ban-giao-claude/CONG-CU-CAN-CAI.md`](ban-giao-claude/CONG-CU-CAN-CAI.md).

## 5. Cài đặt, chạy, kiểm tra, build, phát hành (từng bước)

Mọi lệnh chạy ở thư mục gốc `D:\English App`.

**Nên dùng `python -I`** (chế độ cô lập). Các script tự thêm thư mục của chúng vào đường dẫn import.

### 5.1 Lần đầu trên máy mới
1. Cài Git, GitHub CLI, Python 3.12, ffmpeg (xem `CONG-CU-CAN-CAI.md`).
2. `gh auth login`, đăng nhập tài khoản GitHub có quyền push vào repo `nmndht9999-prog/meolingo` (chỉ đọc thì không cần quyền).
3. `git clone https://github.com/nmndht9999-prog/meolingo.git "D:\English App"`
4. Chỉ khi cần thu giọng đọc mới: tạo venv Kokoro và tải 2 file mô hình (mục 4 và `CONG-CU-CAN-CAI.md`).
5. (Tùy chọn) Chép lại `data/oxford-source/*.pdf` nếu cần trích lại danh sách Oxford. File này không có trên GitHub.

### 5.2 Sửa nội dung và kiểm tra (thay cho "test")
Không có trình biên dịch Swift trên Windows. Bước kiểm tra là các script Python, rồi để CI biên dịch.

```powershell
python -I data/tools/build_content.py          # kiểm tra + xuất content.json (in "OK: … topics, … lessons, … words")
python -I data/tools/vocab_coverage.py A2      # còn từ nào của cấp A2 chưa dạy
python -I data/tools/build_grammar.py          # kiểm tra + xuất grammar.json (in "OK: 68 lessons, 680 exercises, 12 tenses")
C:/Users/Soobi/.venvs/kokoro/Scripts/python.exe data/tools/make_audio.py --models C:/Users/Soobi/.venvs/kokoro/models
```

- `make_audio.py` chỉ thu câu chưa có file, chạy khoảng 1,6 câu/giây. Nên chạy nền. Kết thúc in `OK: N texts, N files`.
- `make_audio.py` lấy câu từ `content.json` (từ + câu ví dụ) và từ `build_grammar.audio_texts()`.
- Sau khi chạy xong, xóa `data/tools/__pycache__`.

### 5.3 Build IPA
1. Commit rồi `git push origin main`. Workflow **Build IPA** tự chạy, mất khoảng 10–20 phút.
2. **Chỉ push, không bấm thêm Run workflow.** Hai lần chạy cùng lúc sẽ hủy lẫn nhau.
3. Theo dõi:
   ```powershell
   & "C:/Program Files/GitHub CLI/gh.exe" run list -R nmndht9999-prog/meolingo -L 2
   & "C:/Program Files/GitHub CLI/gh.exe" run watch <RUN_ID> -R nmndht9999-prog/meolingo --exit-status
   ```
4. Tải IPA: `gh run download <RUN_ID> -R nmndht9999-prog/meolingo -D <thư mục trống>` cho ra `EnglishApp-ipa/EnglishApp.ipa`.
5. Kiểm tra IPA bằng cách giải nén:
   - có `Payload/EnglishApp.app/content.json` và `grammar.json`;
   - số file `Audio/*.m4a` khớp với `index.json`.
6. Chép ra `C:\Users\Soobi\Downloads\MeoLingo.ipa`.

### 5.4 Phát hành (cài lên iPhone)
1. Cài iTunes và iCloud bản tải từ trang Apple, không dùng bản Microsoft Store. Cài Sideloadly.
2. Cắm iPhone, chọn "Tin cậy". Kéo IPA vào Sideloadly, đăng nhập Apple ID (**chủ dự án tự nhập**), bấm Start.
3. Trên iPhone: Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị → Tin cậy. Bật **Chế độ nhà phát triển**.
4. Gửi cho bạn: gửi file IPA, bạn tự cài bằng Apple ID của họ. Lần trước đã gửi qua Gmail/Google Drive.

### 5.5 Quay video demo (khi cần)
- `gh workflow run record-demo.yml -R nmndht9999-prog/meolingo`, rồi tải artifact `demo-recording` (`demo.mp4`, `marks.log`).
- Video giới thiệu dựng bằng HyperFrames trong `video/` hoặc `video-pastel/`: `npm run dev` / `npm run render`.

## 6. Hiện trạng

### Đã xong
- App đầy đủ các màn hình ở mục 2. Bản gần nhất build thành công trên repo `nmndht9999-prog/meolingo` (18/12/2026), IPA khoảng 109 MB, 15.319 file giọng đọc. Kiểm thử logic 11/11 đạt; bài `DiagnosticTests` (UI) đạt; ảnh thật các màn học ở `anh-man-hinh/hoc/` (chụp bằng `gh workflow run diag.yml -f test=ScreenshotTests`).
- Từ vựng A1: 900 từ, 27 chủ đề, 114 bài, có giọng đọc.
- Ngữ pháp: 68 bài (A1 15, A2 12, B1 14, B2 11, C1 10, C2 6), 680 câu, Bảng 12 thì đã nối đủ, có giọng đọc cho 1.188 câu.
- **Từ vựng A2** (commit `888403e`), có giọng đọc cho mọi từ và câu ví dụ (tổng 4.530 file âm thanh):
  - `data/content/a2-01.txt` … `a2-06.txt`: 793 thẻ, 25 chủ đề, 98 bài;
  - 801/801 mục Oxford A2 đã được dạy, vì 5 từ trùng cách viết với A1 (can, close, last, light, may) được gộp nghĩa vào thẻ A1, còn rest, ring, rock có hai nghĩa trong một thẻ.
- **Từ vựng B1** (15/12/2026, người nhận bàn giao yêu cầu), có giọng đọc:
  - `data/content/b1-01.txt` … `b1-07.txt`: 691 thẻ, 20 chủ đề, 86 bài;
  - 699/699 mục Oxford B1 đã được dạy (8 từ đã có thẻ từ trước).
- **Từ vựng B2** (15/12/2026), có giọng đọc:
  - `data/content/b2-01.txt` … `b2-12.txt`: 1.296 thẻ, 33 chủ đề, 162 bài;
  - 1.298/1.298 mục Oxford B2 đã được dạy (2 từ đã có thẻ từ trước).
- **Từ vựng C1** (15/12/2026), có giọng đọc:
  - `data/content/c1-01.txt` … `c1-13.txt`: 1.273 thẻ, 25 chủ đề, 159 bài;
  - 1.295/1.295 mục Oxford C1 đã được dạy (22 từ đã có thẻ từ trước).
- **Từ vựng C2** (16/12/2026): Oxford không có C2, nên C2 dùng **Academic Word List** (Coxhead 2000, Đại học Victoria Wellington), lưu ở `data/awl-words.json` kèm nguồn. Dạy 62 từ đầu mục AWL chưa có ở A1–C1 (bỏ maximise/minimise/utilise vì trùng dạng -ize). File `data/content/c2-01.txt`: 2 chủ đề, 8 bài, có giọng đọc. `build_content.py` kiểm tra cấp C2 theo danh sách AWL.
- **Cambridge English Vocabulary Profile (EVP)** (17/12/2026): lấy từ englishprofile.org (xem không cần đăng nhập; chỉ chép từ + cấp, không chép định nghĩa; app miễn phí, phi thương mại; ghi nguồn đúng điều khoản ở đầu mỗi file). `data/evp-c2-words.json`: 1.705 từ đơn cấp C2; `data/evp-words.json`: 1.384 từ A1–C1 không có trong Oxford. Đã dạy hết (bỏ chữ viết tắt, từ nhạy cảm, tên thương hiệu): C2 thêm 691 từ (`c2-02`…`c2-07`), A1–C1 thêm 1.384 từ (`a1-12`, `a2-07`, `b1-08/09`, `b2-13`…`b2-16`, `c1-14`…`c1-17`). `build_content.py` chấp nhận từ có trong Oxford **hoặc** EVP đúng cấp.
- **Đọc & Viết** (17/12/2026): `data/tools/build_skills.py` → `EnglishApp/Resources/skills.json`. Mỗi cấp 3 bài đọc (4 câu hỏi có giải thích) và 1 bộ 6 câu viết (dịch Việt → Anh, nhiều đáp án được chấp nhận; câu đúng ý nhưng khác chữ người học tự xác nhận). Bài kiểm tra trình độ có thêm 1 bài đọc và điểm riêng từng kỹ năng.
- **Cỡ chữ** theo cài đặt iPhone (Dynamic Type, `Font.app` trong `Theme.swift`, giới hạn xxxLarge); nhãn VoiceOver cho nút biểu tượng.
- **Lưu ý video demo (17/12/2026):** trên máy macos-15 của GitHub, `simctl io recordVideo` có lúc chỉ quay được màn hình chính dù app vẫn chạy bình thường (đã kiểm chứng bằng ảnh chụp `XCUIScreen`). Kiểm tra hiển thị bằng `gh workflow run diag.yml` (bài `DiagnosticTests`, có ảnh chụp thật) thay vì xem video.
- **Kiểm thử tự động** `EnglishAppTests/LogicTests.swift` (chấm câu viết, ngữ pháp, đáp án trắc nghiệm duy nhất trên toàn bộ nội dung…). Chạy tay: `gh workflow run unit-tests.yml` (tốn phút macOS).
- **Giải thích câu trả lời sai** (19/12/2026): `Core/Feedback.swift` + `FeedbackPanel(notes:)`. Từ vựng và nghe chép tự ghép từ thẻ từ; lý do của từng đáp án sai phần ngữ pháp (912) và đọc hiểu (144) viết tay ở `data/explain/*.txt`, gắn vào JSON qua `data/tools/explain_notes.py` (build dừng nếu thiếu lý do). Thêm hoặc sửa đáp án thì phải sửa file này.
- **Phrasal verbs A1–C2** (19/12/2026) theo Cambridge EVP, có giọng đọc: danh sách ở `data/evp-phrasal-verbs.json` (chỉ giữ trên máy, đã .gitignore); B2 ở `data/content/b2-17.txt`, C1 ở `data/content/c1-18.txt`, C2 ở `data/content/c2-08.txt`. Đã đủ mọi cấp (bỏ *sleep with* vì app có thể có học sinh dùng).
- Tổng: 196 chủ đề, 953 bài, 7.620 thẻ từ (A1 914, A2 973, B1 1.096, B2 1.991, C1 1.761, C2 885). A1 gộp Chào hỏi, Con số, Thời gian & lịch, Màu sắc, Từ ngữ pháp thành một chủ đề **Từ cơ bản** (30 bài). Danh sách Oxford 3000/5000 đã dạy hết (A1 chỉ còn mục "a, an" là mạo từ, không làm thẻ).

### Đang dở
- Không có việc nào dở dang trong code. Mọi thay đổi đã commit và đẩy lên `nmndht9999-prog/meolingo`.
- **Khóa TOEIC (mới đề xuất, chưa duyệt):** theo dạng đề TOEIC Listening & Reading của ETS (7 Part), từ vựng theo TOEIC Service List (Browne & Culligan, giấy phép mở, phải ghi nguồn), mức điểm theo bảng quy đổi TOEIC ↔ CEFR của ETS. Ba khóa 450+ / 650+ / 850+. Bước 1 đề xuất: từ vựng + Part 5 + Part 2 + Part 7 (dùng lại máy chấm ngữ pháp, Đọc hiểu, giọng đọc). **Phải làm mockup và chờ chủ dự án duyệt trước khi build.** Câu hỏi tự soạn, không chép đề của ETS.
- Kịch bản `ScreenshotTests` chưa vào được bước Luyện tập (ảnh Luyện tập, Nghe chép, Sổ câu sai chưa có); app không lỗi ở đó (đã kiểm chứng bằng `DiagnosticTests`).

> Kiểm tra nhanh trạng thái thật: `git status`, `git log -3`, `python -I data/tools/vocab_coverage.py B1`.
> Kiểm tra câu nào chưa có giọng đọc: chạy lại `make_audio.py`. Nếu không có file mới thì đã đủ.

### Việc tiếp theo (chỉ làm khi chủ dự án bảo)
- **Nguồn chính thống:** chủ dự án mới yêu cầu từ vựng và chương trình học phải có nguồn sách chính thống. Từ vựng đã theo Oxford 3000/5000. Đã đối chiếu các điểm ngữ pháp chính với English Grammar Profile (Cambridge), xem `data/doi-chieu-ngu-phap-EGP.md`: không bài nào lệch quá một cấp. Bài "Câu chẻ" đã chuyển từ B2 lên C1 (bài 3 của C1) theo EGP; giữ mã cũ `b2-g12` để người học không mất điểm đã làm.
- **C2 mở rộng (tùy chọn):** có thể thêm thành ngữ, collocation… nhưng phải chọn nguồn chính thống trước.
- Dung lượng: mỗi 800 từ thêm khoảng 1.600 file âm thanh, khoảng 12 MB. IPA hiện khoảng 36 MB, đủ tới C1 sẽ khoảng 85 MB. File trên 30 MB không gửi qua giao diện điện thoại hoặc web của Claude được, chỉ hiện trong ứng dụng desktop.

### Lỗi và hạn chế còn tồn tại
- Không có trình biên dịch Swift trên máy. Lỗi biên dịch chỉ lộ ra khi CI chạy.
- Đã chạy thử trên giả lập iPhone (UI test, ảnh chụp thật), **chưa có xác nhận chạy thử trên iPhone thật**, nhất là chấm phát âm.
- Video demo trên máy GitHub có thể chỉ quay được màn hình chính (xem lưu ý ở trên); chủ dự án đã bảo bỏ video.
- 5 thẻ A1 được gộp nghĩa A2 (can, close, last, light, may): câu ví dụ chỉ minh họa nghĩa A1.
- Apple ID miễn phí: app hết hạn sau 7 ngày, tối đa 3 app.
- Bản ghi giọng Kokoro đọc theo câu chữ. Từ đồng hình khác cách đọc (close /kloʊz/ và /kloʊs/) chỉ có một bản đọc.

## 7. Quyết định đã chốt và lý do

| Quyết định | Lý do |
|---|---|
| Build không ký trên GitHub Actions, cài bằng Sideloadly | Không có Mac, không mua Apple Developer ($99). Đã nghe giải thích về TestFlight và chọn ở lại Sideloadly, **đừng gợi ý TestFlight trừ khi họ hỏi** |
| Máy build `macos-15-intel` | 16/12/2026 đổi sang arm64 (`macos-15`) vì Intel hết chỗ 6 lần, thật ra do repo private hết phút build. 18/12/2026 chủ dự án cho về lại Intel vì arm64 quá tải 3 lần liền |
| Không dùng tính năng cần tài khoản trả phí (push notification, iCloud…) | Build không ký với Apple ID miễn phí |
| Từ vựng từ Oxford 3000/5000, nội dung tự viết | Muốn bộ từ có chuẩn CEFR. Không chép định nghĩa, ví dụ, audio của Oxford (bản quyền OUP). Nếu lên App Store phải xin phép OUP hoặc đổi sang danh sách mở như NGSL |
| Chính tả Anh (colour, mum, at the weekend) trong nội dung, phiên âm Mỹ, giọng đọc Mỹ | Khớp danh sách Oxford. Chủ dự án chỉ giữ giọng Mỹ (commit 714b565) |
| Giọng đọc Kokoro thu sẵn, chạy trên máy | Miễn phí, tự nhiên hơn giọng iPhone, không cần mạng |
| Luyện tập chỉ có **một** đáp án đúng theo nghĩa | Tránh câu có hai đáp án cùng nghĩa (MeaningOverlap) |
| Chấm phát âm theo tiêu chí kiểu Cambridge | Chủ dự án yêu cầu |
| Lộ trình ngữ pháp theo CEFR, không học 12 thì ngay từ đầu; có màn **Bảng 12 thì** | Đã giải thích và chủ dự án đồng ý: thì dùng nhiều học trước. Học hết B2 là đủ 12 thì |
| "Rút gọn mệnh đề quan hệ" là bài riêng ở B2 | Chủ dự án yêu cầu |
| Mở hết khóa (`unlockAll = true`) | Để bạn bè trải nghiệm toàn bộ app |
| Từ nhiều nghĩa gộp vào **một thẻ** | Chủ dự án chọn (15/12/2026) |
| Dừng sau A2 | Chủ dự án cũ yêu cầu. Chủ dự án mới đã cho làm B1, B2, C1 (15/12/2026); C2 theo Academic Word List (16/12/2026) rồi Cambridge EVP (17/12/2026, chủ dự án chọn Cambridge, app không bán) |
| Từ vựng và chương trình phải có nguồn sách chính thống | Chủ dự án mới yêu cầu (15/12/2026). Giao diện thì chỉ cần dễ nhìn |
| Video giới thiệu phải quay app thật | Chủ dự án từ chối video dựng từ ảnh mockup |

## 8. Cách đã thử mà không được (đừng lặp lại)

- **Push và bấm Run workflow cùng lúc:** hai lần chạy hủy lẫn nhau. Chỉ push.
- **Máy macOS của GitHub hay hết chỗ** ("job was not acquired"): đang dùng `macos-15-intel` (18/12/2026). Hết chỗ thì chạy lại; vẫn không được thì hỏi chủ dự án trước khi đổi sang `macos-15` (arm64).
- **In tiếng Việt từ Python trên Windows:** lỗi `cp1252`. Phải dùng `sys.stdout.reconfigure(encoding='utf-8')` hoặc chỉ in mã ASCII.
- **`python -I`** bỏ thư mục script khỏi đường dẫn import. Các script đã tự thêm, script mới cũng phải làm vậy.
- **Edge headless `--screenshot`:** có lúc treo sau khi đã ghi xong PNG. Dừng tiến trình đó (theo id của chính mình), file vẫn dùng được.
- **Video giới thiệu bằng ảnh cắt từ mockup:** bị từ chối. Phải quay app thật (UI test trên iPhone ảo, hoặc chủ dự án tự quay màn hình).
- **Tô màu từ trong câu bằng tìm chuỗi thường:** "are" khớp vào "parents". Đã đổi sang tìm nguyên từ bằng regex.
- **Hai phiên âm trong một trường IPA:** làm phần chấm phát âm đếm sai số âm tiết. Chỉ ghi một phiên âm.
- **Câu ví dụ dùng dạng chia của từ (stole, shook…):** app không làm được câu điền từ cho thẻ đó. Đã viết lại để chứa nguyên dạng.

## 9. Yêu cầu, sở thích và quy tắc chủ dự án đã dặn

1. **Luôn trả lời bằng tiếng Việt.**
2. **Cho xem giao diện và nội dung trước, duyệt xong mới build** với tính năng lớn: mockup HTML+PNG trong `design/`, trang duyệt nội dung.
3. Giữ **riêng tư**:
   - không đưa tên, email của chủ dự án vào yêu cầu gửi ra dịch vụ bên ngoài;
   - repo **public** từ 18/12/2026; không commit danh sách từ Oxford/EVP (`data/oxford-words.json`, `data/evp-words.json`, `data/evp-c2-words.json`, đã .gitignore, chỉ giữ trên máy);
   - không đẩy PDF Oxford lên GitHub.
4. **Không nhập mật khẩu** thay chủ dự án: Apple ID, GitHub, Google… họ tự đăng nhập.
5. **Không tiêu tiền hay credit trả phí** khi chưa hỏi.
6. **Tải file về phải xin phép** trước.
7. **Không commit bí mật** (token, mật khẩu, khóa).
8. Commit message tiếng Việt, kết thúc bằng dòng `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Chỉ commit hoặc push khi được yêu cầu, hoặc khi là một phần việc họ đã giao như build IPA.
9. Nội dung phải **tự viết**, không chép định nghĩa. Chính tả Anh, giọng đọc Mỹ.
10. Từ nhiều nghĩa: **gộp vào một thẻ**.
11. Video quảng bá: **dùng app thật**, không dùng ảnh mockup.
12. Khi gửi bản build: kiểm tra IPA, chép vào `C:\Users\Soobi\Downloads\MeoLingo.ipa`, gửi file và báo kết quả bằng tiếng Việt.
13. Báo tiến độ ngắn gọn khi làm việc dài. Khi họ hỏi giữa chừng thì trả lời rồi làm tiếp.

## 10. Dịch vụ bên ngoài, quyền truy cập, biến bí mật

| Dịch vụ | Dùng để | Cần làm lại trên tài khoản mới |
|---|---|---|
| GitHub, repo public `nmndht9999-prog/meolingo` | Lưu code, chạy Actions build IPA | `gh auth login` bằng tài khoản có quyền repo. Nếu đổi chủ repo: cấp quyền collaborator |
| GitHub Actions | Build IPA, quay demo | Không dùng secret nào (chỉ `GITHUB_TOKEN` mặc định). Không cần cấu hình thêm |
| Apple ID (miễn phí) + Sideloadly | Ký và cài app lên iPhone | Chủ dự án tự đăng nhập trong Sideloadly |
| Gmail (connector của Claude) | Từng gửi IPA cho bạn | Kết nối lại connector Gmail trong cài đặt Claude của tài khoản mới |
| Google Drive (connector) | Từng tải IPA lên để chia sẻ | Kết nối lại connector Google Drive |
| HyperFrames (`npx hyperframes`) | Dựng video giới thiệu | Không cần khóa cho các lệnh đã dùng. Nếu dùng tính năng tài khoản thì đăng nhập lại |
| Kokoro (mô hình mở) | Thu giọng đọc | Tải lại 2 file mô hình (xem `CONG-CU-CAN-CAI.md`) |

**Tên biến bí mật:**
- Dự án **không dùng** biến bí mật hay secret nào: không có `.env`, không có secret trên GitHub Actions.
- File `~/.claude/.credentials.json` là thông tin đăng nhập Claude của tài khoản cũ. **Không chép.**

## 11. Những thứ KHÔNG chuyển được, phải tự làm lại

Xem đầy đủ trong [`ban-giao-claude/README.md`](ban-giao-claude/README.md#không-chuyển-được). Tóm tắt:
- Đăng nhập Claude, GitHub CLI, Apple ID/Sideloadly, các connector (Gmail, Drive, Calendar, Canva, Higgsfield, Render, Figma…).
- Lịch sử trò chuyện cũ. Tài liệu này và bộ nhớ trong `ban-giao-claude/memory/` thay thế cho nó.
- Venv Kokoro và 2 file mô hình (~350 MB): cài lại theo hướng dẫn.
- PDF Oxford gốc (`data/oxford-source/`): chép tay nếu cần.
- Hai thư mục video `video/`, `video-pastel/` (~94 MB, chưa commit): chép tay nếu muốn giữ.
- Plugin `ascii-theme` (lấy từ thư mục `C:\Users\Soobi\Documents\claude-mods`, không nằm trong dự án).
