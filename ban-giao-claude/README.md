# Thiết lập Claude cho dự án MeoLingo

Thư mục này gom những gì đang giúp Claude làm việc với dự án, để tài khoản Claude mới dùng lại.
**Không có token, mật khẩu, khóa hay thông tin đăng nhập nào** trong thư mục này. Đã kiểm tra bằng cách tìm các chữ token, secret, password, api key.

Tài liệu chính của dự án: [`../BANGIAO.md`](../BANGIAO.md).

## Nội dung

| Mục | Ở đây | Nguồn gốc trên máy cũ | Cách dùng lại |
|---|---|---|---|
| CLAUDE.md của dự án | [`claude-md/CLAUDE-du-an.md`](claude-md/CLAUDE-du-an.md) (bản giống hệt [`../CLAUDE.md`](../CLAUDE.md)) | `D:\English App\CLAUDE.md` | File ở thư mục gốc repo đã được commit. Claude tự đọc khi mở thư mục dự án |
| CLAUDE.md cá nhân | — | `~/.claude/CLAUDE.md` **không tồn tại** | Không có gì để chuyển |
| CLAUDE.md của dự án video | [`claude-md/CLAUDE-video-hyperframes.md`](claude-md/CLAUDE-video-hyperframes.md) | `video/CLAUDE.md`, `video-pastel/CLAUDE.md` (do HyperFrames tạo) | Chép vào lại thư mục video nếu chuyển cả thư mục video |
| Bộ nhớ tự lưu về dự án | [`memory/`](memory/) (7 file, cập nhật 18/12/2026) | `~/.claude/projects/<thư-mục-dự-án>/memory/` | Chép vào `~/.claude/projects/<tên-thư-mục-dự-án>/memory/` trên máy mới. Tên thư mục là đường dẫn dự án đổi `:` `\` `/` và dấu cách thành `-`, ví dụ `D--English-App` |
| Cài đặt cá nhân | [`settings/user-settings.json`](settings/user-settings.json) | `~/.claude/settings.json` | Gộp vào `~/.claude/settings.json` mới. Trong đó có theme tối, kênh cập nhật `latest`, plugin `ascii-theme` |
| Danh sách plugin, marketplace | [`settings/installed_plugins.json`](settings/installed_plugins.json), [`settings/known_marketplaces.json`](settings/known_marketplaces.json) | `~/.claude/plugins/` | Chỉ để tham khảo. Cài lại bằng lệnh ở dưới |
| Plugin `ascii-theme` (tự làm) | [`plugins/ascii-theme/`](plugins/ascii-theme/) | `~/.claude/plugins/cache/quan-mods/ascii-theme/0.1.0`. Thư mục nguồn gốc `C:\Users\Soobi\Documents\claude-mods` **không còn trên máy** | Xem mục "Cài lại plugin" |
| Công cụ trên máy | [`CONG-CU-CAN-CAI.md`](CONG-CU-CAN-CAI.md) | — | Làm theo từng lệnh |
| Lệnh tùy chỉnh (`commands/`) | — | Không có | — |
| Agents tùy chỉnh (`agents/`) | — | Không có | — |
| Hooks riêng | — | Không có trong `settings.json`. Chỉ có hook bên trong plugin `ascii-theme` | — |
| Cài đặt quyền | — | Dự án không có `.claude/settings.json`, danh sách quyền cho phép sẵn trống | Không cần chuyển |

## Skills

Skills không chép vào đây vì cài lại từ nguồn gốc gọn và mới hơn.

**Skills HyperFrames** (chỉ cần khi làm video giới thiệu). Cài ở `~/.claude/skills/`:
- `hyperframes`, `hyperframes-animation`, `hyperframes-audio`, `hyperframes-cli`, `hyperframes-core`, `hyperframes-creative`, `hyperframes-keyframes`, `hyperframes-registry`, `hyperframes-studio`
- `media-use`, `motion-graphics`, `reverse-any-video`, `style-sampling`

Cài lại (chủ dự án tự chạy trong thư mục `video/`):

```powershell
npx hyperframes skills update hyperframes
npx hyperframes skills update
```

**Skill `teardown`** (~67 MB) không liên quan dự án này, không cần cài lại.

**Skills đồng bộ theo tài khoản claude.ai** (`~/.claude/skills/synced/`):
- algorithmic-art, built-in-browser, canvas-design, chrome-browser, computer-use, deep-research, docs, docx
- electropop-songwriter, google-workspace, import-memory, kinetic-lyric-video, learn, morning, pdf, pptx
- reels-motion, skill-creator, slack-gif-creator, staged-3d-model-video, translate-document, xlsx

Phần lớn là skill có sẵn của Anthropic, tài khoản mới cũng có. Các skill tự thêm vào tài khoản cũ (electropop-songwriter, kinetic-lyric-video, reels-motion, staged-3d-model-video, translate-document) phải thêm lại trong claude.ai → Settings → Skills nếu cần. **Dự án MeoLingo không phụ thuộc skill nào trong số này.**

## Cài lại plugin

```powershell
# 1. Chép plugin vào một thư mục marketplace riêng, ví dụ:
New-Item -ItemType Directory -Force "$env:USERPROFILE\Documents\claude-mods\ascii-theme"
Copy-Item -Recurse -Force "ban-giao-claude\plugins\ascii-theme\*" "$env:USERPROFILE\Documents\claude-mods\ascii-theme\"
```

2. Thêm marketplace dạng thư mục trong `~/.claude/settings.json` (khóa `extraKnownMarketplaces`, giống file `settings/user-settings.json`), rồi bật `ascii-theme@quan-mods`.
3. Plugin này chỉ đổi giao diện, **không bắt buộc** cho dự án.

## Máy chủ MCP và connector

**Máy chủ MCP cục bộ:**
- Không có. `~/.claude.json` không khai báo `mcpServers`.
- Không có file `claude_desktop_config.json`.

**Connector gắn với tài khoản claude.ai** (bật lại trong claude.ai → Settings → Connectors của tài khoản mới):

| Connector | Đã dùng cho dự án? | Ghi chú |
|---|---|---|
| Gmail | Có | Gửi IPA cho bạn bè (luôn hỏi chủ dự án trước khi gửi) |
| Google Drive | Có | Tải IPA lên để chia sẻ |
| Google Docs, Sheets, Slides, Calendar | Không | — |
| Canva, Higgsfield, Render, Claude Docs | Không | Higgsfield là dịch vụ trả phí, không dùng khi chưa hỏi |
| Figma (plugin design) | Không | Cài qua plugin `design` của marketplace `claude-plugins-official` nếu cần |
| Blender | Không | Chạy qua add-on MCP của Blender khi mở Blender |

**Tính năng của ứng dụng desktop Claude** (có sẵn, không cần cài):
- trình duyệt tích hợp;
- Claude in Chrome (tiện ích Chrome);
- điều khiển máy tính (computer use);
- terminal;
- artifacts.

Lần đầu dùng, ứng dụng sẽ hỏi cấp quyền.

## Không chuyển được

Phải tự làm lại trên tài khoản hoặc máy mới:

1. **Đăng nhập Claude** bằng tài khoản mới. `~/.claude/.credentials.json` cố ý không chép.
2. **GitHub:** `gh auth login` và `git` dùng tài khoản có quyền push vào repo `truongbuom02-cyber/meolingo` (public từ 18/12/2026).
   - Nếu tài khoản GitHub mới khác chủ repo: chủ repo vào Settings → Collaborators để mời.
3. **Connector** Gmail, Google Drive… phải kết nối và cấp quyền lại.
4. **Apple ID trong Sideloadly**, iTunes và iCloud: chủ dự án tự đăng nhập. App đã cài trên iPhone vẫn hết hạn sau 7 ngày như cũ.
5. **Lịch sử trò chuyện** với Claude: không chuyển được. `BANGIAO.md` và `memory/` thay thế.
6. **Venv Kokoro và 2 file mô hình** (~350 MB): cài lại theo `CONG-CU-CAN-CAI.md`.
7. **PDF Oxford gốc** `data/oxford-source/`: không có trên GitHub (bản quyền). Chép tay nếu cần trích lại danh sách.
8. **Thư mục video** `video/`, `video-pastel/` (~94 MB, có 2 video đã render): chưa commit, chép tay nếu muốn giữ.
9. **Skills HyperFrames, plugin `ascii-theme`, skills tự thêm trên claude.ai**: cài lại như hướng dẫn ở trên.
10. **Cài đặt riêng của ứng dụng desktop**: quyền cho phép, theme, thông báo… chọn lại trong ứng dụng.
