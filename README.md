# word4mac

macOS Finder에서 `.docx` · `.xlsx` · `.pptx` · `.hwp` · `.hwpx` 파일을 더블클릭하면 **Apple Silicon Mac의 UTM (Windows 11 ARM64)** 내 Microsoft Office(Word · Excel · PowerPoint) 및 **한컴오피스 2020(한글)**로 바로 열고, 저장(`Ctrl+S`) 시 macOS 원본 파일로 자동 동기화하는 통합 도구 및 구축 가이드입니다.

## 주요 기능

- **네이티브 macOS 래퍼 앱 (`UTM Office.app`)**: Swift로 컴파일된 경량 Apple Silicon 앱으로 `.docx`, `.doc`, `.docm`, `.xlsx`, `.xls`, `.xlsm`, `.pptx`, `.ppt`, `.pptm`, `.hwp`, `.hwpx` 기본 연결 앱으로 등록
- **자동 VM 기동 및 포커스**: VM이 꺼져 있거나 일시정지 상태면 `utmctl`로 자동 시작 후 열기, 이미 Office가 실행 중이면 COM(`GetActiveObject`)으로 새 문서 창을 즉시 전면 활성화
- **양방향 자동 동기화**: macOS 어느 폴더의 파일이든(공백·한글·한자 포함, APFS NFD → Windows NFC 자동 정규화) UTM VM으로 전달하고, Windows에서 `Ctrl+S` 저장 시 macOS 원본 파일에 원자적(`os.replace`) 덮어쓰기 동기화
- **임시 잠금 파일(`~$*`) 자동 무시** 및 `--hide` 플래그 적용으로 백그라운드 UTM 창 깜빡임 방지
- **무인 Windows 11 ARM64 + Office v2508 구축 템플릿 포함**:
  - `templates/Autounattend-win11-home-arm64-ko.xml`: Windows 11 Home ARM64 한국어판 무인 설치 + `utm-guest-tools` 자동 설치 + Edge MS 계정 동기화 차단
  - `templates/odt-office-v2508-hb2016-ko.xml`: Office Deployment Tool(ODT)로 Office Home & Business 2016 호환 마지막 빌드 **v2508 (`16.0.19127.20752`, ARM64X, `ko-kr`)** 설치 및 자동 업데이트 고정
  - `scripts/block-ms-sync.ps1`: Edge / OneDrive / Office 클라우드 동기화 완전 차단 스크립트
  - `scripts/backup-utm-vm.sh`: 멀티스레드 `zstd` + 무결성 검사(`zstd -t`) + SHA-256 VM 백업 스크립트

## 구조

```text
word4mac/
├── bin/
│   └── utm-office-open                      # macOS <-> UTM Office 브리지 & 자동 저장 동기화
├── macos/
│   ├── UTMOfficeApp.swift                   # macOS 네이티브 래퍼 앱 소스
│   ├── Info.plist                           # Word/Excel/PowerPoint 문서 타입 등록
│   └── install.sh                           # 빌드·서명·기본 앱 연결 원클릭 설치 스크립트
├── templates/
│   ├── Autounattend-win11-home-arm64-ko.xml # Windows 11 Home ARM64 한국어 무인 설치 XML
│   ├── odt-office-v2508-hb2016-ko.xml       # ODT: Office Home & Business 2016 (v2508 고정)
│   └── odt-office-v2508-o365-ko.xml         # ODT: Microsoft 365 Apps (v2508 고정)
├── scripts/
│   ├── block-ms-sync.ps1                    # Edge / OneDrive / Office 클라우드 동기화 차단
│   └── backup-utm-vm.sh                     # UTM VM zstd 백업 + 무결성 검증
└── README.md
```

## 빠른 설치 (macOS)

### 사전 준비
1. **UTM** (`/Applications/UTM.app`) 설치 및 Windows 11 ARM64 VM에 **UTM Guest Tools (`qemu-ga`)** + **Microsoft Office** 설치 완료
2. VM UUID 확인:
   ```bash
   /Applications/UTM.app/Contents/MacOS/utmctl list
   ```

### 설치 실행
```bash
git clone https://github.com/uijin-hong/word4mac.git
cd word4mac
./macos/install.sh "<YOUR_UTM_VM_UUID>" "<WINDOWS_USERNAME>"
```

예시:
```bash
./macos/install.sh "0671592E-E8B8-4B6D-9941-DD00B0BA9495" "Master"
```

설치가 완료되면:
- `~/.local/bin/utm-office-open` 설치
- `~/.config/word4mac/config.json`에 VM UUID 및 Windows 사용자명 저장
- `/Applications/UTM Office.app` 컴파일·서명·LaunchServices 등록
- `.docx`, `.doc`, `.docm`, `.xlsx`, `.xls`, `.xlsm`, `.pptx`, `.ppt`, `.pptm` 기본 앱을 `UTM Office.app`으로 자동 지정

## Windows 11 ARM64 + Office v2508 구축 요약

### 1. Windows 11 Home ARM64 한국어판 무인 설치
1. Microsoft 공식 사이트에서 Windows 11 ARM64 한국어 ISO 다운로드
2. `utm-guest-tools-latest.iso` 압축 해제 후 루트의 `Autounattend.xml`을 `templates/Autounattend-win11-home-arm64-ko.xml`로 교체하고 하이브리드 ISO 재생성:
   ```bash
   hdiutil makehybrid -iso -joliet -default-volume-name "UTM_UNATTEND_HOME" \
     -o utm-guest-tools-unattend-ko.iso ./utm-unattend-dir
   ```
3. UTM에서 QEMU `aarch64` (`virt`, UEFI, TPM, 8 GB RAM, 4 Cores, 64 GB NVMe) VM 생성 후 두 ISO를 USB CD/DVD로 마운트하여 부팅하면 무인으로 설치 및 `utm-guest-tools`까지 완료됩니다.

### 2. Office v2508 (`16.0.19127.20752`, ARM64X 한글판) 설치
1. Microsoft 공식 Office Deployment Tool(ODT) 압축 해제
2. `templates/odt-office-v2508-hb2016-ko.xml` (또는 `odt-office-v2508-o365-ko.xml`)을 사용하여 설치:
   ```cmd
   setup.exe /configure odt-office-v2508-hb2016-ko.xml
   ```
   - `Updates Enabled="FALSE"`로 설정되어 있어 Office 2016 호환 버전인 **v2508**에 고정됩니다.

### 3. Edge · OneDrive · Office 클라우드 동기화 차단
영구 라이선스(Office 2016/2019/2021/2024) 정품 인증 후 Word에서 **Account > Sign out**으로 로그아웃한 뒤 관리자 PowerShell에서 실행:
```powershell
.\scripts\block-ms-sync.ps1
```

## 트러블슈팅

- **로그 확인**: `~/Library/Logs/word4mac.log`
- **특수문자(`$`, 공백, 한글, 한자) 포함 파일명**: PowerShell 작은따옴표 리터럴 + UTF-8 BOM 런처 + NFC 정규화로 안전하게 처리되며, Office 임시 잠금 파일(`~$*`)은 자동 무시됩니다.
- **기존 macOS Office로 되돌리기**: Finder에서 파일 **Get Info > Open with**에서 Microsoft Word / Excel / PowerPoint 선택 후 **Change All...** 클릭

## License

MIT
