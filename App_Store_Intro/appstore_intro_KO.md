# xGRC — App Store 한국어 문구 / Korean App Store Copy

App Store Connect에 그대로 붙여 넣을 수 있는 한국어 문구입니다. 각 항목에 글자 수 상한을,
각 블록 아래 대괄호 안에 Python `len()`으로 잰 실제 글자 수를 적었습니다(한글은 한 글자 =
1자. App Store Connect도 바이트가 아니라 글자로 셉니다).

**App Store Connect 현지화: '한국어'(앱 로케일 `ko`).** 한국어 현지화는 하나뿐입니다.
iPhone·iPad 앱과 단독으로 실행되는 Apple Watch 앱이 같은 App Store 레코드에 들어 있으므로,
이 페이지에서 세 가지를 모두 소개합니다.

영어 원문은 [appstore_intro.md](appstore_intro.md)에 있으며, 이 파일은 그 스토어용 항목과
일대일로 대응합니다. 일본어는 [appstore_intro_JA.md](appstore_intro_JA.md).
**기능에 관한 내용(기능, 제한, 호환 카메라와 그 단서, 개인정보)을 바꿀 때는 모든 언어
파일을 함께 고쳐야 합니다.** 영어판에 없는 주장은 넣지 않았습니다.

**이 문구는 기계 번역 기반 초안입니다.** 제출 전에 한국어 원어민 검토가 필요합니다(마지막
'확인되지 않은 사항').

**영어 그대로 두는 것:** 심사 메모(App Review Information → Notes), App Privacy 답변,
TestFlight 문구는 번역하지 않습니다. 원문은 [appstore_intro.md](appstore_intro.md)를 참고하세요.

**1.0.1용으로 업데이트**(2026-11-05): 설명에 Panasonic LUMIX, GoPro HERO9 이상, RICOH THETA X / A1을 추가하고 '새로운 기능'을 1.0.1 내용으로 바꿨습니다. 추가한 부분도 기계 번역 기반 초안입니다.

---

## 용어 대조표 — 앱 자체의 한국어 문자열(`ko.json`)에서

문구는 이 표의 단어를 씁니다. 여기서 다른 단어를 쓰면 사용자는 화면에 없는 것을 찾게 됩니다.

| English | 한국어 ko |
|---|---|
| Shutter | 셔터 |
| Shoot | 촬영 |
| Focus | 초점 |
| Focused | 초점 맞음 |
| Half-press | 반셔터 |
| AF hold | AF 유지 |
| Bulb | 벌브 |
| Release delay | 릴리즈 지연 |
| Intervalometer | 인터벌 촬영 |
| Timelapse | 타임랩스 |
| Frames | 프레임 수 |
| Interval / Every | 간격 |
| Shutter open | 셔터 개방 시간 |
| Geotag | 지오태그 |
| Geotagging | 지오태깅 |
| GPS tracks | GPS 트랙 |
| Session | 세션 |
| End session | 세션 종료 |
| Pair / Pairing mode | 페어링 / 페어링 모드 |
| Pair again | 다시 페어링 |
| Forget | 지우기 |
| Fired · confirmed | 촬영됨 · 확인됨 |
| Sent | 전송됨 |
| Not confirmed | 미확인 |
| Auto reconnect / Auto disconnect | 자동 재연결 / 자동 연결 해제 |
| Remote + Geotag / Remote only / Geotag only | 리모컨 + 지오태그 / 리모컨만 / 지오태그만 |
| Tap to shoot | 탭하여 촬영 |
| Double Tap (손 제스처) / double tap (화면) | 이중 탭 / 두 번 탭 |
| Settings | 설정 |
| About | 정보 |
| Live Activity | 실시간 현황 |
| Lock Screen / Dynamic Island | 잠금 화면 / Dynamic Island |

카메라 쪽 메뉴 이름(`Bluetooth Rmt Ctrl`, `Location Info. Link` 등)은 제조사의 한국어 표기를
확인하지 못해 앱에서도 영어 그대로 표시합니다.

---

## 개요 / At a glance

| 항목 | 한국어 ko |
|---|---|
| 앱 이름 | xGRC - 카메라 리모컨 & 지오태그 |
| 부제목 | 손목 위의 셔터와 GPS |
| 기본 카테고리 | 사진 및 비디오(Photo & Video) |
| 보조 카테고리 | 유틸리티(Utilities) |
| 연령 등급 | 4+ |
| 요구 사항 | iOS 17.0 이상(iPhone, iPad), watchOS 10.0 이상(Apple Watch) |

카테고리는 입력하는 것이 아니라 고르는 것이며, App Store Connect가 자동으로 번역합니다.

---

## 앱 이름 (30자)

```
xGRC - 카메라 리모컨 & 지오태그
```
[21]

아이콘 아래 이름은 `xGRC` 그대로입니다. 브랜드 이름 `xGRC`는 번역하지 않습니다. Apple은
이름과 부제목을 검색에 반영하므로 '카메라', '리모컨', '지오태그', '셔터', 'GPS', '손목'은
키워드에서 반복하지 않습니다.

---

## 부제목 (30자)

```
손목 위의 셔터와 GPS
```
[13]

---

## 프로모션 텍스트 (170자 — 새 빌드 없이 변경 가능)

```
iPhone, iPad, Apple Watch로 카메라 셔터를 누르세요. 시간 지정 벌브, 릴리즈 지연, 타임랩스, 그리고 모든 사진에 GPS. 동글 없이. 계정 없이. 수집하는 데이터도 없습니다.
```
[110]

---

## 키워드 (100자, 쉼표 구분, 공백 없음)

```
인터벌촬영,타임랩스,벌브,트리거,미러리스,dslr,exif,지오태깅,위치,사진,촬영,릴리즈,장노출,원격,무선,로그,위치기록
```
[68]

이름과 부제목의 단어(카메라, 리모컨, 지오태그, 셔터, GPS, 손목)는 넣지 않았습니다.
**브랜드 이름은 넣지 않습니다**(Sony, Fujifilm, Canon, Nikon, Ricoh, Panasonic, GoPro와 그 한국어 표기).
키워드 칸의 상표는 흔한 리젝트 사유입니다. 설명에서는 호환성으로 이름을 밝히며, 이는
허용됩니다.

---

## 설명 (4,000자)

블록 전체를 그대로 붙여 넣으세요. 문단은 일부러 한 줄의 긴 행으로 썼습니다.
App Store Connect는 줄바꿈을 모두 그대로 보존하므로, 손으로 줄을 나누면 스토어에서
문장이 중간에 끊겨 보입니다. 제목 앞의 ■는 영어판의 대문자 제목에 해당합니다.

```
xGRC는 iPhone, iPad, Apple Watch를 카메라용 Bluetooth 리모컨으로, 그리고 카메라의 GPS로 만들어 줍니다. Sony, Fujifilm, Canon, Nikon, Ricoh, Panasonic, GoPro 카메라에 내장된 Bluetooth와 직접 통신하므로, 동글도, Wi-Fi도, 제조사 앱을 기다릴 필요도 없습니다.

■ 한 번 탭하면 초점, 두 번 탭하면 촬영
셔터는 어디서나 똑같이 작동합니다. 한 번 탭하면 초점을 맞추고, 두 번 탭하면 촬영합니다. 순간을 기다리는 동안 초점을 고정해 두고 싶다면 AF 유지를 사용하세요.

■ 실제로 촬영됐을 때만 '촬영됨'
카메라가 촬영을 확인해 주는 경우, xGRC는 '촬영됨'이라고 표시하고 횟수를 셉니다. 카메라의 Bluetooth에 확인 기능이 없으면 대신 '전송됨'이라고 표시합니다. '확인됨'과 '전송됨' 카운터는 결코 사실을 꾸미지 않습니다.

■ 케이블 없는 장노출
• 시간 지정 벌브: 최대 99분 59초까지 설정하고 한 번 탭하면, 카운트다운이 끝날 때 셔터가 저절로 닫힙니다
• 1~60초의 릴리즈 지연으로, 셔터가 작동할 때 손은 이미 카메라에서 떨어져 있습니다
• 타임랩스를 위한 인터벌 촬영: 간격, 프레임 수 또는 중지할 때까지, 시작 대기 시간, 선택 사항인 셔터 개방 시간

■ 모든 사진에 GPS
xGRC는 기기의 위치와 시각을 카메라로 보내고, 카메라는 촬영하는 사진마다 이를 기록합니다. iPhone에서는 잠금 상태에서도 계속 작동하며 Dynamic Island와 잠금 화면에 표시됩니다. Apple Watch에서는 iPhone을 집에 두고도 단독으로 지오태깅합니다. 세션마다 GPS 트랙이 각 위치의 시각과 함께 기기에 보관됩니다. iPhone과 iPad에서는 지도 위의 점으로 볼 수 있고, 어느 기기에서든 CSV 파일로 내보낼 수 있습니다.

■ 제대로 된 Apple Watch 앱
검색, 페어링, 촬영, 지오태깅까지 워치에서 합니다. iPhone이 필요 없습니다. Apple Watch Series 9, Ultra 2 및 이후 모델에서는 검지와 엄지로 이중 탭하면 셔터가 작동하므로, 카메라를 든 손은 그대로 두면 됩니다. '탭하여 촬영'을 켜면 화면을 한 번 탭하는 것만으로 초점을 맞추고 촬영합니다. 스마트 스택 타일에서 세션 상태를 한눈에 볼 수 있습니다.

■ 현장을 위해 만들었습니다
• '리모컨 + 지오태그', '리모컨만', '지오태그만' 중에서 선택
• 자동 재연결: 카메라가 깨어나거나 범위 안으로 돌아오면 세션을 다시 이어 갑니다
• 자동 연결 해제: 아무 조작이 없는 시간이 이어지면 카메라를 놓아 줍니다(변경하지 않으면 15분)
• 단축어와 제어 항목: 촬영, 초점, 지오태깅 시작 및 중지
• iPhone과 iPad에서 라이트, 다크 또는 시스템 모양
• 장갑을 낀 손으로도 쓰기 쉬운 큰 컨트롤과 뚜렷한 햅틱
• 13개 언어 지원, 설정에서 선택

■ 호환 카메라
• Bluetooth 리모컨 기능이 있는 Sony Alpha, ZV, RX, FX 카메라
• Fujifilm X 및 GFX
• Canon EOS 및 PowerShot: 리모컨 또는 스마트폰 페어링
• Nikon: 리모컨(ML-L7) 모드
• Ricoh GR III, GR IIIx, GR IV
• Bluetooth를 지원하는 Panasonic LUMIX(S5, S5II 등)
• GoPro HERO9 이상: 리모컨 셔터로
• RICOH THETA X, A1: 360° 사진용 리모컨 셔터로
Bluetooth로 할 수 있는 일은 카메라마다 다릅니다. 초점, 벌브, 지오태깅을 모든 브랜드나 모드에서 쓸 수 있는 것은 아닙니다. 전체 목록은 '정보'에서 연결되는 프로젝트의 GitHub 페이지에 있습니다.

■ 처음부터 개인정보를 지키도록 설계
계정도, 분석도, 광고도, 서버도 없습니다. 위치는 Bluetooth를 통해 사용자의 카메라로만, 그리고 내보내거나 삭제할 때까지 기기에 남는 트랙으로만 갑니다. xGRC는 GPLv3 라이선스의 오픈 소스입니다.

xGRC는 Sony, Fujifilm, Canon, Nikon, Ricoh, Panasonic, GoPro와 제휴 관계가 없습니다. 브랜드 이름은 각 소유자의 상표입니다.
```
[2,090]

영어판과 같이 앱 안의 Bluetooth 기록, '카메라 깨어 있게 유지'(Sony 지오태깅 옵션), iPad의
사이드바 레이아웃은 일부러 쓰지 않았습니다. **호환 카메라의 각 줄은 '지원'보다 좁게
썼습니다**(제목도 '지원 카메라'가 아니라 '호환 카메라'). 영어판과 같이 기기 테스트 결과가
나오기 전에는 넓히지 마세요.

---

## 새로운 기능 (4,000자) — 버전 1.0.1

```
• Panasonic LUMIX 지원(셔터, 초점, 시간 지정 벌브, 지오태깅)
• GoPro HERO9 이상을 리모컨 셔터로 지원
• RICOH THETA X, A1을 360° 사진용 리모컨 셔터로 지원
• 설정 › 정보에서 GPLv3 라이선스 표시
• Apple Watch 시트의 닫기 버튼을 더 잘 보이게 개선
```
[176]

---

## 스크린샷 캡션

**7장.** 이미지 렌더링과 재생성 방법은 [AppStorePreview/](../AppStorePreview/README.md)를
참고하세요. 캡션을 바꿀 때는 `AppStorePreview/tools/frames.json`의 `lines`를 고쳐 다시
렌더링합니다. 작은 기기 크기에서도 잘리지 않도록 캡션은 짧은 두 줄로 맞췄습니다.
Apple Watch 스크린샷에는 캡션을 넣지 않습니다.

| # | English | 한국어 (1행 / 2행) | 화면 |
|---|---|---|---|
| 1 | A remote for your camera. / No dongle, no maker app. | 카메라를 위한 리모컨. / 동글도, 제조사 앱도 없이. | 세션 화면, Sony 연결 및 지오태깅 중 |
| 2 | It says fired only when / the camera confirms it. | 카메라가 확인할 때만 / '촬영됨'이라고 말합니다. | 촬영됨 · 확인됨, 확인된 촬영 36회 |
| 3 | Set a bulb time. / One tap, it closes itself. | 벌브 시간을 정하고, / 한 번 탭하면 저절로 닫힘. | 2분 30초 벌브 카운트다운 |
| 4 | Timelapses with / no cable to carry. | 타임랩스도 / 케이블 없이. | 인터벌 촬영 진행 중 |
| 5 | Your phone's GPS, / in every photo. | 휴대폰의 GPS를 / 모든 사진에. | 지도가 있는 지오태깅 화면 |
| 6 | Made for mirrorless / and compact cameras. | 미러리스와 / 컴팩트 카메라를 위해. | 카메라 목록(iPad에는 없음) |
| 7 | A release delay, / hands off the camera. | 릴리즈 지연으로, / 카메라에서 손을 떼고. | 10초 릴리즈 지연 카운트다운 |

**6번에는 브랜드 이름을 넣지 않습니다.** 영어판처럼 '미러리스와 컴팩트 카메라'라고만
씁니다(앱 화면에 보이는 카메라 이름은 그대로 둡니다).

**한국어 스크린샷은 기기 언어를 한국어로 바꿔 다시 찍어야 합니다.** 영어 UI 이미지를
한국어 페이지에 올리면 성의 없어 보입니다.

---

## 심사 메모 · App Privacy · TestFlight

**영어 그대로. 번역하지 않습니다.** 심사 메모, App Privacy 답변, TestFlight 문구는
[appstore_intro.md](appstore_intro.md)의 원문을 그대로 씁니다.

---

## 한국어 작성 메모

- **문장은 '-습니다/-세요'체로 통일.** 앱의 문장도 같은 체입니다. 제목, 캡션, 글머리표는
  명사형으로 끝내도 됩니다.
- **'촬영됨'은 확인된 촬영에만.** 앱과 같이 확인이 없는 촬영은 '전송됨'. 이 구분이 홍보의
  핵심이므로 바꿔 말하지 마세요.
- **'이중 탭'과 '두 번 탭'을 섞지 않기.** '이중 탭'은 Apple Watch의 손 제스처(Apple의 한국어
  표기), '두 번 탭'은 화면을 두 번 탭하는 것입니다.
- **백그라운드 촬영을 약속하지 않기.** Apple Watch에서는 xGRC가 화면에 있어야 하고,
  iPhone에서는 브랜드에 따라 다릅니다.
- **가격을 쓰지 않기.** App Store Connect에서 설정합니다.
- **처음 세 줄이 전부.** 그 뒤는 스토어에서 '더 보기' 뒤에 숨습니다.

---

## 확인되지 않은 사항

1. **이 문구는 기계 번역 기반 초안입니다.** 제출 전에 한국어 원어민 검토가 필요합니다.
   특히 앱 이름·부제목·캡션의 어감과, '릴리즈 지연', '지오태깅', '지오태거'가 대상
   사용자에게 자연스러운지.
2. **'릴리즈 지연'은 제조사 공통 용어가 아닙니다.** 카메라 쪽 '셀프타이머' 드라이브
   모드(Canon 리모컨 촬영에 필요)와 구분하기 위한 선택입니다. 바꿀 때는 `ko.json`과 함께
   바꾸세요.
3. **카메라 메뉴 이름은 영어 그대로.** 한국어 메뉴의 카메라에서는 표기가 다릅니다. 제조사의
   한국어 표기를 확인하면 `ko.json`의 해당 문자열을 고치세요.
4. **'Light' 모양은 '라이트'.** xMosaique 용어집의 '명암'은 조명 효과를 뜻하므로, 화면 모양의
   Light에는 Apple의 표기인 '라이트'를 썼습니다.
