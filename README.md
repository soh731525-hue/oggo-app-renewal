# 오지고랜드 유저앱 리뉴얼 (Flutter)

오지파크 · 마이랜드 · 내 정보 세 영역의 리뉴얼을 Flutter로 옮긴 것입니다.
웹 프로토타입(`app.html`)에서 검증한 로직과 12월 시안의 디자인 토큰을 그대로 가져왔습니다.

## 폴더 구성

```
lib/
  core/
    tokens.dart      디자인 토큰 — 시안 픽셀에서 직접 샘플링한 색·치수·글자
    constants.dart   확정 상수 — 확률표·단계표·한도·캐릭터·업종
    models.dart      서버와 주고받는 자료형
    api.dart         ★ API 연동 지점 — 이 파일만 바꾸면 서버에 붙는다
    app_state.dart   전역 상태 (ChangeNotifier)
  widgets/           3D 버튼·카드·칩·탭바 등 공통 부품
  screens/
    myland/          출석 · 이번주 미션 · 미니게임 입구
    ogpark/          이벤트 · 공모전 · 커뮤니티
    me/              프로필 · 캐릭터 · 관심 업종 · 설정
    games/           오지빙글(룰렛) · 오지팡팡
test/
  logic_test.dart    확률·한도·단계·출석 계산 검증
  smoke_test.dart    전 화면 렌더와 탭 이동 검증
```

`android/` `web/` 폴더는 레포에 두지 않습니다. CI가 `flutter create`로 만들어 붙입니다.

## 서버 연동

`lib/core/api.dart` 의 함수 본문만 실제 호출로 교체하면 됩니다. 화면 코드는 건드리지 않습니다.

주의 — **오지빙글의 멈출 칸은 서버가 먼저 결정합니다.** 앱은 받은 칸 번호에 맞춰
멈추는 연출만 합니다. 현재 `Api.bingleSpin` 안에 들어 있는 추첨 로직은 서버로 옮겨야 하는 부분입니다.

## 확정 수치

| 항목 | 값 |
|---|---|
| 룰렛 칸 | 1 / 3 / 5 / 10 / 20 / 50 M |
| 칸별 확률 | 70 / 15 / 8 / 4.5 / 2 / 0.5 % (합 100%, 기댓값 2.65M) |
| 하루 참여 | 빙글 2회 + 팡팡 1회 = 3회 |
| 월 한도 | 게임별 150M (합계 300M) |
| 관심 업종 | 최대 3개 |
| 출석 보너스 | 7일마다 티켓 1장 추가 |

## 확인이 필요한 사항

- 오지팡팡 점수 기준 — 기획서 제안값(600/1200/2200/3400/4800)으로는 1단계 도달이 0.2%,
  6단계가 28.3%로 쏠려 한 판 평균이 23.48M이 됩니다(목표 6.75M).
  4,000판 시뮬레이션으로 뽑은 보정값(2500/3800/5000/6300/7700)이 평균 6.70M으로 맞습니다.
  현재 보정값을 적용했고, 화면에서 두 기준을 바꿔 볼 수 있게 해 두었습니다. **어느 쪽을 쓸지 결정 필요**
- 팡팡 보드 크기 — 시안은 6×7, 기획서 본문은 7×7
- REJECTED 점수 상한 — 기획서 8,000점. 시뮬레이션에서 8,000점 초과가 2.1% 나오고
  최고 11,250점이 찍혀서 **12,000점으로 올리는 것을 제안**
- 회원점 카테고리 전체 목록 (현재 15개만 반영)
- Noto Sans KR 번들 여부 — 지금은 기기 기본 글꼴을 씁니다
- 바코드 생성에 쓸 회원 식별값

## 빌드

GitHub Actions가 push마다 자동으로 돌립니다 — 정적 분석 → 테스트 → APK → 웹.
APK는 Actions 실행 결과의 Artifacts에서 받을 수 있습니다.

로컬에서 돌릴 때:

```bash
flutter create --project-name oggo_app --org kr.ogplatform --platforms=android,web /tmp/shell
cp -r /tmp/shell/android ./android && cp -r /tmp/shell/web ./web
flutter pub get
flutter analyze
flutter test
flutter run
```
