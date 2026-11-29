# 패키지 안내서

`modules/*/packages.nix`의 선언과 짝을 이루는 **도구 안내서** 모음.
선언만 해 두고 문서를 안 남기면 깔려 있다는 사실 자체를 잊어버리기 때문에,
"왜 넣었는지 + 어떻게 쓰는지 + 무엇을 일부러 안 넣었는지"를 주제별로 적는다.

문서 단위는 패키지가 아니라 **시나리오**다 — 한 문서 안의 도구들은 같은 상황에서
함께 꺼내 쓰게 된다.

선언 쪽은 `modules/shared/packages.nix` 가 `core` 와 **묶음**(`web` · `containers` · `cloud` ·
`backend` · `security` · `media` · `documents` · `mobile` · `mobile-e2e` · `toys`, macOS 의 `ios`)
으로 나뉘어 있고, 호스트가 `local.packages.bundles` 로 고른다(기본값은 전부). 그래서 아래
문서의 도구가 어느 기계에는 없을 수 있다 — `nix shell nixpkgs#<이름>` 으로 한 번 쓰거나,
그 호스트의 묶음 목록에 이름을 더한다.

묶음에 넣을 만큼 여러 기계가 쓰지 않는 무거운 패키지는 그 호스트 파일의
`local.packages.extra = with pkgs; [ ... ];` 에 적는다. 빼면 다음 switch 에서 PATH 에서
사라지고, 디스크는 `nix run .#clean` 같은 gc 가 비운다. 어느 호스트가 무엇을 고르고
있는지는 `nix run .#inventory` 가 한 화면에 찍는다(묶음 · 빠진 묶음 · extra · cask).
GUI 앱도 같은 구조다 — macOS 는 `modules/darwin/casks.nix`(`local.casks`), NixOS 는
`modules/nixos/gui-apps.nix`(`local.guiApps` 에 묶음 이름). 각각의 `core` 는 모든 기계에 깔린다.

가벼운 기계에 무엇을 뺄지의 기준과 실측 크기는 [`footprint.md`](footprint.md),
다시 재는 것은 `nix run .#footprint -- <호스트>`.

| 문서 | 다루는 상황 |
|---|---|
| [`web-toolchain.md`](web-toolchain.md) | Next/Nest 소스를 읽고 고치고 검증 (LSP·biome·ast-grep) |
| [`backend-protocols.md`](backend-protocols.md) | curl이 못 닿는 전송 — 메시지 브로커와 gRPC (kcat·nats·grpcurl·buf) |
| [`local-backing-services.md`](local-backing-services.md) | 컨테이너 없이 의존 서비스 세우기 + postgres 들여다보기 (mailpit·seaweedfs·process-compose) |
| [`browser-tooling.md`](browser-tooling.md) | 로컬 웹 앱을 눈으로/스크립트로 확인 (스크린샷·픽셀 비교·HTTP 검사) |
| [`local-https-proxy.md`](local-https-proxy.md) | prod의 도메인·쿠키·HTTPS 조건을 로컬에서 재현 (caddy·mkcert·cloudflared) |
| [`security-hygiene.md`](security-hygiene.md) | 시크릿·취약점·정적 검사 게이트 (sops·gitleaks·trivy·semgrep·lefthook) |
| [`nix-hygiene.md`](nix-hygiene.md) | 이 저장소 자체를 고칠 때 — 린트·빌드 관찰·세대 비교 (statix·deadnix·nvd) |
| [`mobile.md`](mobile.md) | 실기기(폰)에서 보고 조작하기, iOS/Android 툴체인 (adb·scrcpy·…) |
| [`everyday-tools.md`](everyday-tools.md) | 개발 무관 일상 편의 — 다운로드·이미지·문서·전송·한국어 zip (yt-dlp 짝들) |
| [`screencast.md`](screencast.md) | 화면 녹화를 데모 영상으로 — 녹화 함정, 자막·카드 입히기(`apps/screencast`), 더 높은 품질의 도구 (ffmpeg·gifski) |
| [`rice-toys.md`](rice-toys.md) | 터미널 취미 영역 — 일을 하지 않는 것들과 녹화 (cmatrix·cbonsai·cava·vhs) |

## 단독 문서가 없는 것들

한 줄이면 충분한 도구는 `packages.nix`의 주석이 정본이다. 예: `iredis`는
"pgcli의 redis 대응물" 이상 설명할 게 없다. 주석 한 줄로 부족해지는 순간
(레시피·함정이 생기는 순간) 여기로 승격한다.

## 관련 문서

- [`../03-operating-on-macos.md`](../03-operating-on-macos.md) — 패키지를 더한 뒤의 반영 절차
- [`../02-this-repo.md`](../02-this-repo.md) — 선언이 어느 파일로 흘러가는지
