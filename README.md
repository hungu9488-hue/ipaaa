# LabKit 2.0 — bản iOS (SwiftUI)

Bản iOS dựng lại đúng 21 module của `LabKit-v2.0-TanHung.apk`:
cùng thứ tự, cùng màu (`#070B16` nền, accent `#2FE3C4`), cùng emoji, cùng 6 ngôn ngữ
(English / Tiếng Việt / Español / Français / 日本語 / 中文 — lấy nguyên văn 271 chuỗi từ APK).

Bạn đã có cert riêng trên ESign → chỉ còn thiếu **file `.ipa` chưa ký**. Repo này sinh ra nó
trên cloud (GitHub Actions, miễn phí), không cần Mac.

---

## Các bước (khoảng 10 phút)

### 1. Tạo repo trên GitHub
- Vào https://github.com/new → đặt tên bất kỳ (ví dụ `labkit-ios`) → chọn **Public** (Actions miễn phí không giới hạn) → Create.

### 2. Đưa code lên
Cách dễ nhất trên điện thoại/máy tính:
- Trong repo: **Add file → Upload files**
- Kéo **toàn bộ** nội dung bên trong thư mục này vào (gồm `LabKit/`, `LabKitResources/`, `project.yml`,
  và thư mục ẩn `.github/`) → Commit.

Nếu trình duyệt không cho kéo thư mục ẩn `.github`:
- **Add file → Create new file** → gõ tên `.github/workflows/ios.yml` → dán nội dung file
  `.github/workflows/ios.yml` trong gói này → Commit.

### 3. Build
- Vào tab **Actions** → chọn workflow **Build unsigned IPA** → **Run workflow** (nhánh main).
- Đợi ~5–8 phút. Xong sẽ có artifact tên **LabKit-unsigned-ipa**.

### 4. Tải về
- Mở lần chạy vừa xong → kéo xuống mục **Artifacts** → tải `LabKit-unsigned-ipa` (file .zip).
- Giải nén → được `LabKit-unsigned.ipa`.

### 5. Ký bằng ESign và cài
- Mở **ESign** → tab **Files / 文件** → **Import** file `LabKit-unsigned.ipa`.
- Bấm vào file → **Signature / 签名** → chọn cert bạn đã mua (p12 + mobileprovision).
- Nếu ESign hỏi **Bundle ID**, để nguyên `com.tanhung.labkit`, hoặc tích "change bundle id"
  và đặt theo đúng App ID trong cert của bạn.
- Ký xong → **Install / 安装**.

---

## Nếu bước build báo đỏ

Gửi mình đoạn log lỗi (dòng có chữ `error:`), mình sửa lại và đẩy bản mới — không cần làm lại từ đầu.

## Ghi chú kỹ thuật

- Bundle ID: `com.tanhung.labkit` · version 2.0 (build 3) · deployment target iOS 15.0 · arm64.
- IPA sinh ra **không ký** (đúng thứ ESign cần để ký lại bằng cert của bạn).
- Cảm biến: iOS chỉ cho app đọc gia tốc, con quay, từ kế, áp kế, GPS, micro, bước chân.
  Cảm biến ánh sáng / độ ẩm / nhiệt độ / tiệm cận là Android-only, iOS không mở API nên các mục đó
  hiển thị "không có cảm biến" thay vì bịa số.
- Âm thanh: micro dùng cho Oscilloscope, Spectrum, Sound level, Clap timer; loa dùng cho Tone generator.
- Dữ liệu nằm hoàn toàn trên máy, không cần mạng, không tài khoản.

## Cấu trúc

```
project.yml                 # khai báo project cho XcodeGen
.github/workflows/ios.yml   # build trên macOS runner → .ipa
LabKitResources/strings.json# 6 ngôn ngữ (271 khoá)
LabKit/
  LabKitApp.swift           # splash → intro → home
  Theme.swift               # màu + component dùng chung
  I18n.swift                # đa ngôn ngữ
  Modules.swift             # 21 module + router
  Views/                    # Onboarding, Home
  Modules/                  # 4 nhóm màn hình
  Core/                     # cảm biến, audio, parser, hoá học, đơn vị
  Assets.xcassets/          # icon + màu
```
