# Smart Commit Command

Thực hiện git commit an toàn theo đúng convention của project. Tự động loại trừ secrets, .env files, generated files và build artifacts.

## Instructions

### Bước 1 — Kiểm tra git status

Chạy `git status` để xem tất cả files thay đổi.

### Bước 2 — Loại trừ files KHÔNG được commit

Tuyệt đối KHÔNG stage các file sau:

**Secret / Credentials:**
- `.env`, `.env.local`, `.env.*.local`
- `secrets.json`, `credentials.json`
- `*.pem`, `*.key`, `*.crt`
- `google-services.json`, `GoogleService-Info.plist`
- `**/firebase_options.dart` nếu chứa real keys
- `backend/.env`

**Generated / Build artifacts (Convention #4):**
- `pubspec.lock`
- `*.g.dart` (freezed, json_serializable)
- `build/`, `.dart_tool/`
- `android/build/`, `android/.gradle/`
- `ios/Pods/`, `ios/build/`
- `coverage/`
- Platform generated files:
  - `linux/flutter/generated_plugin_registrant.cc`
  - `linux/flutter/generated_plugins.cmake`
  - `macos/Flutter/GeneratedPluginRegistrant.swift`
  - `windows/flutter/generated_plugin_registrant.cc`
  - `windows/flutter/generated_plugins.cmake`
- `devtools_options.yaml`
- `*.iml`, `.idea/`, `.vscode/` (nếu có)

**Thư mục local Supabase:**
- `supabase/.branches/`
- `supabase/.temp/`

### Bước 3 — Scan secrets trong staged files

Chạy script kiểm tra:

```bash
cd /Users/tuanvm37/badminton_championship
./scripts/verify-no-secrets.sh
```

Nếu phát hiện secret → **DỪNG NGAY**, không commit. Hướng dẫn user xử lý.

### Bước 4 — Stage đúng files

Chỉ stage source code và documentation:

```bash
# Stage theo nhóm (KHÔNG dùng git add -A hoặc git add .)
git add <specific-files-or-dirs>
```

**Được phép stage:**
- `lib/**/*.dart` — Dart source code
- `pubspec.yaml` — Dependencies (KHÔNG phải pubspec.lock)
- `*.md` — Documentation
- `.claude/**` — Claude commands & layers
- `backend/supabase/migrations/*.sql` — DB migrations
- `scripts/*.sh` — Shell scripts
- `CLAUDE.md`, `structure.md`
- `.env.example`, `.env.development`, `.env.staging`, `.env.production` — Templates (không có real keys)
- `android/app/build.gradle`, `ios/Runner/Info.plist`, `web/index.html` — Config files
- `assets/**` — Assets

### Bước 5 — Phân tích thay đổi & tạo commit message

Đọc `git diff --staged` để hiểu nội dung thay đổi, sau đó tạo commit message theo format:

```
type(scope): description

[body - giải thích WHY nếu cần]

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>
```

**Type rules:**
| Type | Dùng khi |
|------|---------|
| `feat` | Feature mới |
| `fix` | Bug fix |
| `docs` | Chỉ thay đổi documentation/layers |
| `style` | Format code, không đổi logic |
| `refactor` | Refactor, không thêm feature/fix bug |
| `test` | Thêm/sửa tests |
| `chore` | Build, config, dependencies |
| `ci` | CI/CD pipeline |

**Scope rules** (folder/feature bị thay đổi):
- `auth`, `home`, `match`, `tournament`, `player`
- `theme`, `di`, `core`, `convention`, `flow`
- `api`, `ui`, `config`, `deps`, `layers`

**Description rules:**
- Imperative mood: "add" không phải "added"
- Không capitalize chữ đầu
- Không dấu chấm cuối
- Tối đa 72 ký tự
- Mô tả WHAT thay đổi

**Ví dụ tốt:**
```
feat(match): implement match entry form with live preview
fix(home): resolve ticker overflow and nav bar overflow
docs(layers): add theme convention to layer 2
refactor(auth): rename Session enum to MatchSession
chore(deps): update supabase_flutter to 2.5.0
```

### Bước 6 — Thực hiện commit

```bash
git commit -m "$(cat <<'COMMIT_MSG'
type(scope): description

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>
COMMIT_MSG
)"
```

### Bước 7 — Báo cáo kết quả

Hiển thị:
- ✅ Commit hash + message
- 📁 Danh sách files đã commit
- ⚠️ Danh sách files BỊ BỎ QUA (secrets, generated) nếu có
- 📌 Reminder: run `git push origin <branch>` khi sẵn sàng

---

## Ví dụ sử dụng

```
/commit
/commit feat(home): add match schedule button to navbar
/commit fix(auth): handle null session on Google OAuth callback
```

Nếu không truyền commit message → tự động phân tích diff và tạo message phù hợp.
