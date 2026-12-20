# 타워 디펜스 (Roblox)

## 바로 플레이
`TowerDefense.rbxlx`를 더블클릭해 로블록스 스튜디오에서 열고 **F5**(플레이)를 누릅니다.

| 조작 | PC | 모바일 |
|---|---|---|
| 타워 고르기 | 1~5 또는 편성 칸 버튼 | 편성 칸 버튼 |
| 설치 | 바닥 클릭 | 바닥 탭 → "여기에 설치" |
| 취소 | Q | 편성 칸 버튼 다시 누르기 |
| 업그레이드/판매 | 타워 클릭 | 타워 탭 |

## 어디를 고치면 되나
- `src/shared/Config.luau`: 타워, 적, 웨이브, 길, 시작 코인 등 모든 숫자
- `src/client/Text.luau`: 한국어/영어 문구, 타워 이름과 설명
- `src/client/Menu.luau`: 메인 메뉴 (게임 시작, 편성, 설정, 상점)
- `src/client/Sounds.luau`: 효과음
- `src/shared/TowerModel.luau`: 타워 모양
- `src/server/`: 게임 규칙 (이동, 공격, 설치 검사, 웨이브 진행)
- `src/client/`: 화면 UI, 입력, 효과

## 수정하는 방법 (하나만 골라 쓰세요)
1. **스튜디오에서 직접**: 같은 이름의 스크립트가 ReplicatedStorage.Shared, ServerScriptService.Server, StarterPlayerScripts.Client에 있습니다.
2. **파일로**: 이 폴더에서 `rojo serve`를 실행하고 스튜디오의 Rojo 플러그인에서 Connect를 누르면 파일 변경이 바로 반영됩니다. 플레이스 파일을 새로 만들려면 `rojo build -o TowerDefense.rbxlx`.
