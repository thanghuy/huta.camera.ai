# Plan: bảng thông số kiểu chụp (`ShotSpec`) → sinh `GuideFrame`

Nhánh: `feature/chinh-khung-chup`. Trạng thái: **kế hoạch, chưa code**.
Phạm vi: chỉ logic thuần + nối vào chỗ đang dùng `ShotMode.guideFrame`. Không đổi luồng chụp, không thêm kiểu mới.

## 1. Mục tiêu

- Một nơi duy nhất mô tả mỗi kiểu chụp: số người, bộ phận phải thấy, bố cục khung, hiển thị.
- `GuideFrame` được **tính** từ tham số theo chuẩn nhiếp ảnh (1/3, headroom, không cắt ở khớp), không còn bảng 15 dòng số tay.
- Mỗi tỉ lệ (4:3 / 16:9 / 1:1) có tham số riêng; phần chung khai một lần (cách lai "C").
- Thumbnail trên `ModeStrip` khớp điểm cắt thật.
- Hành vi hiện tại giữ nguyên nếu không chủ ý đổi: mọi chỗ lệch với bảng cũ phải được liệt kê và duyệt.

## 2. Thiết kế dữ liệu (file THUẦN, đầu file `// PURE …`)

### 2.1 `CropPoint` (điểm cắt dưới, bằng bộ phận cơ thể)
`belowFeet`, `midShin`, `midThigh`, `waist`, `chest`, `shoulders`. Mỗi điểm cắt gắn với:
- `BodyCoverage` tương ứng (luật khớp không mâu thuẫn khung),
- tỉ lệ cơ thể chuẩn (đầu → điểm cắt = bao nhiêu % chiều cao người) để tính chiều cao khung.

### 2.2 `ShotSpec` (một phần tử của mảng)
Khối **chung**:
- `mode: ShotMode`, `requiredPeople`, `scoresEveryone`
- `cropPoint: CropPoint` → suy ra `coverage`
- `subjectAspect` (rộng ÷ cao của người trên màn hình, mục tiêu)
- `labelKey`, `detailKey` (khoá `L10n`, không literal)

Khối **theo tỉ lệ** `[AspectRatio: LayoutParams]` — chỉ ghi phần ghi đè:
- `headroom` (% hộp phía trên đầu)
- `subjectHeight` (% hộp)
- `horizontalAnchor` (giữa, hay lệch 1/3 trái/phải)
- `sideMargin` tối thiểu (Đôi / Nhóm)
- `bottomSafeInset` (vùng nút đè; 16:9 lớn nhất)

Có `defaultLayout` cho mọi tỉ lệ; entry theo tỉ lệ chỉ ghi trường khác mặc định.

### 2.3 `GuideFrameBuilder`
Hàm thuần: `(ShotSpec, AspectRatio, isLandscape) → GuideFrame`.
Thứ tự: lấy layout (mặc định + ghi đè) → tính chiều cao khung từ `subjectHeight` và `headroom` → tính chiều rộng từ `subjectAspect` và tỉ lệ hộp → đặt theo `horizontalAnchor` → kẹp vào vùng an toàn (`bottomSafeInset`, `sideMargin`).
Không `Date()`, không UIKit; tham số thời gian không có.

### 2.4 Ghi đè tay
Cho phép một ô khai thẳng `GuideFrame` cố định (ví dụ Nhóm 16:9 ngang theo design 20). Quy tắc: ghi đè tay thắng bộ tính; mỗi ghi đè phải có comment lý do và một test riêng.

### 2.5 Màn ngang
Giữ cách hiện tại (suy từ khung 1:1, chiều cao và top giữ nguyên, rộng chia `longOverShort`). Không thêm khoá hướng máy ở đợt này. Quyết định lại sau khi thử máy thật.

## 3. Giá trị tham số ban đầu (giả thuyết, tinh chỉnh trên máy thật)

Nguyên tắc: mắt gần đường 1/3 ở Cận cảnh; không cắt ở khớp; headroom Toàn thân lớn hơn Cận cảnh; hình dạng người nhất quán giữa các tỉ lệ.

| Kiểu | Điểm cắt | Ghi chú giá trị |
|---|---|---|
| Toàn thân | `belowFeet` | Một `subjectAspect` cho cả 3 tỉ lệ (sửa lệch 0.58 → 0.44 hiện nay); 16:9 ghi đè `bottomSafeInset` |
| Nửa người | `waist` (**đã chốt: giữ điểm cắt ở eo**) | Không đổi `coverage`/luật khớp; chưa cần đổi thumbnail |
| Cận cảnh | `shoulders`/`chest` | Giữ gần nguyên bảng cũ; mắt ≈ 1/3 trên |
| Đôi | `waist`/`midThigh` theo Nửa người | Lề ngang ≥ 8%, đối xứng |
| Nhóm | như Đôi | Lề ngang ≥ 4–6%; ghi đè tay cho ngang 16:9 |

Việc đầu tiên của bước 1 là in bảng 15 ô cũ cạnh bảng 15 ô mới, đánh dấu ô nào lệch > 2 điểm phần trăm để duyệt.

## 4. Các giai đoạn

### GĐ 0 — Chốt quyết định (cần người duyệt)
- Điểm cắt của Nửa người (eo hay giữa đùi).
- Danh sách ô được phép lệch so với bảng cũ.
- Cách "lai C": mặc định + ghi đè theo tỉ lệ.

### GĐ 1 — Mô hình + bộ tính khung (thuần, chưa nối vào app)
- Thêm `CropPoint`, `ShotSpec`, `LayoutParams`, `GuideFrameBuilder`, bảng `ShotSpec.all` (5 kiểu + Tự do).
- Chưa đổi `ShotMode.guideFrame`. Chạy song song với bảng cũ để so sánh.
- Test: xem mục 5.

### GĐ 2 — Nối vào `ShotMode`
- `ShotMode.guideFrame(for:)` và `(for:isLandscape:)` đọc từ `ShotSpec`; **giữ nguyên chữ ký** để `CameraScreen`, `CameraPipeline`, `MiniViewfinder`, benchmark không phải sửa.
- `requiredPeople`, `scoresEveryone`, `coverage`, `isGuided` đọc từ spec; xoá các `switch` trùng lặp.
- Giữ `ShotMode+Style` (`label`, `detail`) nhưng lấy khoá từ spec.
- Bảng cũ chuyển thành **fixture test** ("golden") để so sánh, rồi xoá khỏi code chính.

### GĐ 3 — Thumbnail khớp điểm cắt
- `ModeFiguresShape` nhận điểm cắt từ spec (hoặc `CropPoint`), vẽ hình cắt đúng chỗ.
- `ModeStrip` / `ModeList` / onboarding đọc danh sách từ `ShotSpec.all` (thứ tự và chữ).
- File SwiftUI: **chưa build được trên Linux** → ghi rõ trong báo cáo.

### GĐ 4 — Fixbug và tinh chỉnh
- Vòng lặp: chạy test thuần → build Mac (`verify.sh`) → screenshot → máy thật → sửa tham số.
- Danh sách lỗi dự kiến để soát: khung chạm nút 16:9, hình dạng người sai, Đôi/Nhóm mất đối xứng, Nửa người đổi điểm cắt làm luật khớp quá chặt/lỏng (mất % khớp, không đạt "Chuẩn rồi"), thumbnail lệch khung thật.

## 5. Kế hoạch test (XCTest, chạy được bằng `test-pure-linux.sh`)

**Test mới `ShotSpecTests` / `GuideFrameBuilderTests`:**
1. **Golden so bảng cũ:** với mỗi ô 15 ô, khung mới so với khung cũ; ô lệch phải nằm trong danh sách ngoại lệ đã duyệt, ô khác phải bằng nhau (dung sai 0.5 điểm %).
2. **Bất biến mọi ô (5 kiểu × 3 tỉ lệ × dọc/ngang):**
   - khung nằm trọn trong [0,1]²;
   - chiều rộng > 0.3 (như test hiện có);
   - đáy khung ≤ 1 − `bottomSafeInset`;
   - hình dạng thật (rộng × tỉ lệ hộp ÷ cao) nằm trong dung sai quanh `subjectAspect`.
3. **Đối xứng:** Đôi / Nhóm có lề trái = lề phải (trừ ô có `horizontalAnchor` khác).
4. **Cận cảnh:** mắt (ước lượng từ headroom + tỉ lệ cơ thể) nằm trong ±5 điểm % quanh 1/3.
5. **Lai C:** ô không ghi đè dùng mặc định; ô có ghi đè chỉ đổi trường được ghi.
6. **Ghi đè tay:** Nhóm 16:9 ngang bằng đúng `GuideFrame(12, 16, 76, 64)`.
7. **Nhất quán `CropPoint` ↔ `BodyCoverage`:** mỗi spec có coverage suy ra đúng, và nhóm khớp bắt buộc là tập con của `boxJoints` (giữ test hiện có).
8. **Màn ngang:** giữ các test landscape hiện có (cùng top/cao với 1:1, căn giữa, cùng hình dạng).
9. **Danh sách:** `ShotSpec.all` đủ 6 kiểu, đúng thứ tự dải, không trùng.
10. **Cập nhật test cũ:** `ShotModeTests` (bảng số cũ) chuyển thành golden; test `requiredPeople`/`coverage` đọc từ spec.

**Test đã có phải vẫn xanh:** `FrameMatcherTests`, `CameraLayoutTests`, `PreviewMappingTests`, `ShotModeTests` (phần còn lại).

**Nếu Nửa người đổi điểm cắt:** thêm test `FrameMatcher` cho điểm cắt mới (có hông, có/không có đầu gối) và cập nhật `PoseFixtures` nếu cần.

## 6. Benchmark

Khung được tính mỗi lần đổi kiểu/tỉ lệ/hướng máy, và `FrameMatcher` đọc khung mỗi frame (10 Hz).
- **Benchmark mới `GuideFrameBuilderBenchmarks`:** tính khung cho toàn bộ 5 × 3 × 2 tổ hợp; đo p50/p95 và so ngân sách (mục tiêu: không đáng kể so với `FrameMatcher`, vài micro-giây).
- **Benchmark hiện có phải không xấu đi:** `FrameMatcherBenchmarks`, `FrameGuidanceBenchmarks` (chúng gọi `guideFrame(for:)`; nếu khung tính lại trong vòng lặp nóng, phải **cache** theo `(mode, ratio, isLandscape)`).
- Quy tắc: nếu bộ tính khung chạm vòng lặp mỗi frame thì ghi vào cache khi `configure(mode:ratio:)`, không tính lại mỗi frame.
- Chạy: `test-pure-linux.sh` (benchmark thuần) và `verify.sh --bench` trên Mac.

## 7. Fixbug / quy trình xác minh

1. Linux: `casube.ios/scripts/test-pure-linux.sh` (cần `dockerd &` trước) → phải pass, kèm benchmark.
2. Mac: `casube.ios/scripts/verify.sh` → build Xcode, unit test iOS, screenshot simulator cho Camera mỗi kiểu × tỉ lệ.
3. Screenshot: so khung với lưới 1/3 và với thanh công cụ / dải kiểu chụp.
4. Máy thật (checklist mục 3 của `plan-new-flow-v2.md`): mỗi kiểu × tỉ lệ, đứng đủ/thiếu/thừa, camera trước dọc/ngang; đo mắt/cằm/vai; ghi lại ô nào phải chỉnh.
5. Mỗi vòng sửa chỉ đổi **tham số** trong bảng, không đụng bộ tính; thêm test hồi quy cho lỗi đã gặp.

## 8. Rủi ro

| Rủi ro | Giảm thiểu |
|---|---|
| Khung tính ra lệch ý thiết kế | Golden test + danh sách ngoại lệ được duyệt + ghi đè tay |
| Đổi điểm cắt Nửa người làm luật khớp lỏng/chặt | Tách thành bước có cờ riêng; test `FrameMatcher` mới; thử máy thật |
| Chạm vùng nút 16:9 | `bottomSafeInset` + test bất biến |
| Hiệu năng (tính khung mỗi frame) | Cache theo `(mode, ratio, orientation)`; benchmark |
| File view chưa build | Nói rõ "chưa build"; chỉ báo xong sau `verify.sh` trên Mac |
| Phạm vi phình ra | Không thêm khung thích ứng (looking room, số người động) trong đợt này |

## 9. Ngoài phạm vi

- Khung thích ứng theo hướng nhìn / số người.
- Thư viện dáng mẫu, kiểu chụp mới.
- Khoá hướng máy riêng cho màn ngang (xét lại sau máy thật).

## 10. Tiêu chí hoàn thành

- `ShotMode.guideFrame` đọc hoàn toàn từ `ShotSpec`; bảng 15 dòng cũ không còn trong code chính.
- Toàn bộ test thuần + benchmark pass trên Linux.
- `verify.sh` trên Mac build OK, screenshot đủ danh sách màn.
- Danh sách ô lệch so với bảng cũ đã được duyệt.
- Ghi vào mục "Việc đang dở" của `CLAUDE.md` phần còn lại (máy thật).
