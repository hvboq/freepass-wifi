# 기여 안내

freepass-wifi에 관심을 가져 주셔서 감사합니다. 참여하시는 모든 분은 [행동 강령](https://github.com/freepass-wifi/.github/blob/main/CODE_OF_CONDUCT.md)을 지켜 주세요.

- 질문은 [Discussions](https://github.com/freepass-wifi/freepass-wifi/discussions/categories/q-a)에 남겨 주세요.
- 특정 운영체제의 버그 제보와 제안, PR은 그 운영체제의 저장소로 보내 주세요: [macOS](https://github.com/freepass-wifi/freepass-wifi-macos), [Linux](https://github.com/freepass-wifi/freepass-wifi-linux), [Windows](https://github.com/freepass-wifi/freepass-wifi-windows).
- 보안 문제는 [보안 정책](https://github.com/freepass-wifi/.github/blob/main/SECURITY.md)에 따라 비공개로 알려 주세요.

## 모든 운영체제 판이 지키는 규칙

- 명령어는 `on`, `off`, `status`로 이루어져야 합니다.
- 모든 연결은 와이파이 인터페이스에 묶습니다. 실패하면 브라우저로 인증 페이지를 열도록 해주세요.
- 데이터는 `first.wifi.olleh.com/starbucks/` 아래로만 POST합니다.
- 범용 URL·HTTP 기능은 넣지 않습니다.
- 로그의 URL에서는 `ID`, `ip`, `mac`, `ap_mac` 값을 가려주세요.

## 릴리스

- 태그는 `vX.Y.Z`로 정식 릴리스로 올려주세요. 사용자에게 아직 내보내지 않을 릴리스는 prerelease로 올려 주세요.
- 파일마다 `.sha256`을 함께 올립니다. 첫 칸이 소문자 16진수 64자인 SHA-256 값이어야 하며, `sha256sum` 출력을 그대로 쓰면 됩니다.

## 한 줄 설치에 연결하기

Linux와 Windows 판은 이 저장소의 한 줄 설치로 설치됩니다. 한 줄 설치는 각 운영체제 저장소에서 GitHub가 Latest로 표시한 릴리스를 받아 아래 순서로 처리합니다. 아래 형식을 지키면 따로 맞추지 않아도 연결됩니다.

1. `freepass-wifi`가 이미 있으면 `freepass-wifi status`를 실행합니다. 표준 출력이 `freepass-wifi is off`로 시작하면(`freepass-wifi is off (not installed)`는 제외) 꺼진 것으로, 그 밖의 출력은 켜진 것으로 봅니다.
2. 압축 파일과 `.sha256`을 받아 값이 같은지 확인합니다.
3. 압축을 풀고, 푼 폴더에서 설치 스크립트를 인자 없이 실행합니다. Linux는 `./install.sh`, Windows는 `powershell -ExecutionPolicy Bypass -File install.ps1`로 실행합니다.
4. 1에서 꺼져 있었다면 `freepass-wifi status`를, 아니었다면 `freepass-wifi on`을 실행합니다.

### 릴리스 파일

| | Linux | Windows |
|---|---|---|
| 압축 파일 | `freepass-wifi-linux-<arch>.tar.gz` | `freepass-wifi-windows-<arch>.zip` |
| 맨 위에 있어야 할 파일 | `freepass-wifi`, 실행 권한이 있는 `install.sh` | `freepass-wifi.exe`, `install.ps1` |

- `<arch>`는 `amd64` 또는 `arm64`입니다. 지원하는 것만 올리면 됩니다.
- 압축 파일에 다른 파일(`LICENSE` 등)이 함께 있어도 됩니다.

### 설치 스크립트

- 설치만 합니다. 켜거나 끄지 않고, 켜짐/꺼짐 설정도 바꾸지 않습니다.
- 이전 버전이 실행 중이어도 설치가 성공해야 합니다. 새 버전은 4단계의 `on`이 띄웁니다. Windows에서는 실행 중인 exe의 이름을 바꾼 뒤 새 파일을 넣는 방법을 쓸 수 있습니다.
- 설치가 끝나면 `freepass-wifi`를 이름만으로 실행할 수 있어야 합니다. Linux에서는 4단계가 같은 셸에서 바로 실행하므로 현재 `PATH`(예: `/usr/local/bin`)에 설치하고, Windows에서는 사용자 PATH에 추가합니다.
- 일반 사용자 권한으로 실행됩니다. 관리자 권한이 필요하면 스크립트가 직접 요청합니다.
- 성공하면 0으로 끝납니다. 실패하면 오류를 출력하고 0이 아닌 값으로 끝냅니다.

### 명령

- `status`: 꺼져 있으면 표준 출력이 `freepass-wifi is off`로 시작하게 출력합니다. 업데이트할 때는 이미 설치된 버전이 이 질문에 답하므로, 이 문구는 바꾸지 않습니다.
- `on`: 관리자 권한 없이 켭니다. 이미 켜져 있어도 다시 시작해서 새로 설치한 버전이 돌게 합니다.
