#!/usr/bin/env bash
set -euo pipefail

# Yêu cầu: đã cài gh (brew install gh) và đăng nhập (gh auth login)
REPO="${1:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"
echo "Đang cấu hình GitHub RM cho repo: $REPO"

# 1. Tạo toàn bộ Labels (Bảng 5.5)
create_label() {
  local name="$1" color="$2" desc="$3"
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force
}

create_label "feature" "0E8A16" "FEAT — Tính năng sản phẩm"
create_label "use-case" "1D76DB" "UC — Ca sử dụng"
create_label "non-functional" "F9D0C4" "SUPL — Yêu cầu phi chức năng"
create_label "bug" "D73A4A" "Bug report"
create_label "change-request" "B60205" "CR — Yêu cầu thay đổi"

create_label "NEED-01" "0B2E59" "Tự động hóa đăng ký môn"
create_label "NEED-02" "0B2E59" "Minh bạch thông tin đào tạo"
create_label "NEED-03" "0B2E59" "Cảnh báo học vụ sớm"

create_label "P0-Critical" "B60205" "Must-have, blocker"
create_label "P1-High" "D93F0B" "Must-have (nhưng không blocker)"
create_label "P2-Medium" "FBCA04" "Should-have"
create_label "P3-Low" "0E8A16" "Could-have / Nice-to-have"

create_label "needs-analysis" "5319E7" "Cần BA phân tích"
create_label "ready-for-dev" "006B75" "Đã sẵn sàng để dev code"
create_label "in-progress" "FBCA04" "Đang được thực hiện"
create_label "blocked" "D73A4A" "Bị chặn bởi dependency"

create_label "FURPS-F" "BFDADC" "Functionality"
create_label "FURPS-U" "BFDADC" "Usability"
create_label "FURPS-R" "BFDADC" "Reliability"
create_label "FURPS-P" "BFDADC" "Performance"
create_label "FURPS-S" "BFDADC" "Supportability"

# 2. Tạo 3 Milestones (Bảng 5.6)
create_milestone() {
  local title="$1" desc="$2"
  gh api "repos/$REPO/milestones" -f title="$title" -f description="$desc" >/dev/null 2>&1 || true
}

create_milestone "Phase 1 — MVP" "Tháng 1–4: NEED-01 + FEAT-01, FEAT-02, FEAT-04. UC cốt lõi: Đăng ký môn, Xếp TKB, Đăng nhập."
create_milestone "Phase 2 — Enhanced" "Tháng 5–8: NEED-02 + FEAT-03. UC mở rộng: Tra cứu CTDT, Xem lịch sử, Dashboard."
create_milestone "Phase 3 — Advanced" "Tháng 9–12: NEED-03 + FEAT-05. UC nâng cao: Cảnh báo học vụ, Báo cáo phân tích, AI suggestions."

# 3. Tạo Issues mẫu (2 NEED, 3 FEAT, 3 UC, 1 SUPL)
N1_URL=$(gh issue create --repo "$REPO" --title "[NEED-01] Tự động hóa đăng ký môn học" --label "feature,NEED-01,P0-Critical" --milestone "Phase 1 — MVP" --body "Giảm thời gian xử lý đăng ký môn học từ 5 ngày xuống < 1 ngày.")
N2_URL=$(gh issue create --repo "$REPO" --title "[NEED-02] Minh bạch thông tin đào tạo" --label "feature,NEED-02,P1-High" --milestone "Phase 2 — Enhanced" --body "Cho phép sinh viên tra cứu CTDT, lịch sử học tập và tiến độ tín chỉ trực tuyến.")

UC1_URL=$(gh issue create --repo "$REPO" --title "[UC] UC-DK-01: Đăng ký môn học" --label "use-case,NEED-01,P0-Critical,ready-for-dev" --milestone "Phase 1 — MVP" --body "## User Story
**Là một** sinh viên,
**tôi muốn** chọn môn học từ danh sách môn được mở và đăng ký,
**để** hoàn thành việc đăng ký môn học cho học kỳ mà không cần đến phòng đào tạo.

## FEAT liên quan
- FEAT ID: FEAT-01 (Đăng ký môn học trực tuyến)

## Acceptance Criteria
- [ ] Sinh viên đã đăng nhập có thể xem danh sách môn được mở
- [ ] Hệ thống tự động kiểm tra điều kiện tiên quyết
- [ ] Hệ thống kiểm tra sĩ số còn trống và trùng lịch
- [ ] Sau khi đăng ký thành công, email xác nhận được gửi trong 5 phút")

UC2_URL=$(gh issue create --repo "$REPO" --title "[UC] UC-DK-02: Hủy đăng ký môn học" --label "use-case,NEED-01,P1-High,needs-analysis" --milestone "Phase 1 — MVP" --body "## User Story
**Là một** sinh viên,
**tôi muốn** hủy môn học đã đăng ký trong thời gian cho phép,
**để** điều chỉnh kế hoạch học tập kịp thời.

## FEAT liên quan
- FEAT ID: FEAT-01 (Đăng ký môn học trực tuyến)")

UC3_URL=$(gh issue create --repo "$REPO" --title "[UC] UC-DK-03: Xem lịch sử đăng ký" --label "use-case,NEED-02,P2-Medium,needs-analysis" --milestone "Phase 2 — Enhanced" --body "## User Story
**Là một** sinh viên,
**tôi muốn** xem lại lịch sử các học phần đã đăng ký qua các kỳ,
**để** đối chiếu và theo dõi tiến độ học tập.

## FEAT liên quan
- FEAT ID: FEAT-03 (Tra cứu lịch sử & CTDT)")

UC1_NUM=$(basename "$UC1_URL")
UC2_NUM=$(basename "$UC2_URL")
UC3_NUM=$(basename "$UC3_URL")

gh issue create --repo "$REPO" --title "[FEAT] FEAT-01: Đăng ký môn học trực tuyến" --label "feature,NEED-01,P0-Critical" --milestone "Phase 1 — MVP" --body "## NEED liên quan
- NEED ID: NEED-01
- Mô tả NEED: Tự động hóa đăng ký môn học, giảm thời gian từ 5 ngày xuống < 1 ngày

## Các UC liên quan (Task List)
- [ ] #$UC1_NUM UC-DK-01: Đăng ký môn học
- [ ] #$UC2_NUM UC-DK-02: Hủy đăng ký môn học"

gh issue create --repo "$REPO" --title "[FEAT] FEAT-02: Xếp thời khóa biểu tự động" --label "feature,NEED-01,P1-High" --milestone "Phase 1 — MVP" --body "## NEED liên quan
- NEED ID: NEED-01
- Mô tả NEED: Tự động hóa đăng ký môn học"

gh issue create --repo "$REPO" --title "[FEAT] FEAT-03: Tra cứu lịch sử & CTDT" --label "feature,NEED-02,P2-Medium" --milestone "Phase 2 — Enhanced" --body "## NEED liên quan
- NEED ID: NEED-02
- Mô tả NEED: Minh bạch thông tin đào tạo

## Các UC liên quan (Task List)
- [ ] #$UC3_NUM UC-DK-03: Xem lịch sử đăng ký"

gh issue create --repo "$REPO" --title "[SUPL] SUPL-P-01: Hiệu năng — phản hồi <= 2s với 5.000 CCU" --label "non-functional,FURPS-P,NEED-01,P0-Critical" --milestone "Phase 1 — MVP" --body "## Loại SUPL
Performance (FURPS-P)

## FEAT liên quan
- FEAT-01: Đăng ký môn học trực tuyến
- FEAT-02: Xếp thời khóa biểu tự động

## Acceptance Criteria
- [ ] Performance test với JMeter: 5.000 CCU, thời gian phản hồi trung bình <= 2s, percentile 95 <= 3s"

echo "Hoàn tất khởi tạo Labels, Milestones và Issues cho $REPO."
