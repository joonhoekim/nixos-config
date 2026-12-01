# nixos-config

> English: [README-EN.md](README-EN.md)

macOS(nix-darwin + home-manager)와 NixOS를 위한 개인 Nix 설정.

**호스트 목록은 `hosts/<플랫폼>/` 아래의 디렉토리 그 자체다.** flake에 따로 등록하는
목록은 없고, 디렉토리 이름이 곧 flake 타겟이자 `networking.hostName`이다. 새 기계를
붙이는 건 `./apps/setup`이 한다 — [NixOS 첫 빌드](#nixos-첫-빌드) 참고.

NixOS 설정은 **hostname**으로 키잉된다 — 예: `.#mn56`. 호스트 디렉토리는 실제로 존재하는 머신만 만든다(그
머신에서 생성한 `hardware-configuration.nix`가 필요하다).

macOS도 Mac 한 대가 `hosts/darwin/<hostname>/` 하나이고 hostname(`LocalHostName`)으로
키잉된다. 전용 디렉토리가 없는 Mac은 **아키텍처**로 키잉한 공용 설정(`hosts/darwin/`,
예: `.#aarch64-darwin`)을 쓴다 — 새 Mac의 첫 switch나 포크를 위한 자리이고, 계속 쓸 Mac은
그 Mac에서 `./apps/setup`을 돌려 전용 디렉토리를 만든다. 인텔 Mac(`x86_64-darwin`)은 nixpkgs 26.11이 지원을 끊어서 제외했다 —
되살리려면 26.05 darwin 브랜치에 고정한 별도 nixpkgs input이 필요하다.

계정 이름·git 신원·authorized key는 `users/<이름>.nix` 한 장에 있고(계약은
[users/README.md](users/README.md)), 어느 사람을 쓸지는 호스트가
`hosts/<플랫폼>/<이름>/identity.nix`에서 고른다. 포크해서 쓸 때 고치는 파일이 이 둘뿐이라
`git pull`이 충돌하지 않는다.

데스크톱 환경은 greetd 위의 **subline** 세션 하나다 — 터치 우선 컴포지터이고
([modules/nixos/subline](modules/nixos/subline)), 로그인 화면·셸·화면 키보드도 subline 이
그린다. 데스크톱 환경 모듈을 켜지 않으므로 키링·블루투스 같은 기반은
[modules/nixos/desktop.nix](modules/nixos/desktop.nix)가 직접 켜고, 카메라·그림 보기 같은
기본 앱은 [modules/nixos/gui-apps.nix](modules/nixos/gui-apps.nix)에 있다.

라이싱 파일(터미널 룩, macOS 의 창 관리자 설정)은 Nix가 관리하지 않는다. `~/.config`의
평범한 쓰기 가능한 파일이라 저장하면 앱이 바로 다시 읽는다. 레포 사본은 백업 겸 새 머신용
시드이며, 살아있는 설정을 되받아 저장하는 건 `apps/rice/save`다.
반대 방향 — 레포를 먼저 고쳤거나 다른 머신의 커밋을 가져왔을 때 그것을 라이브에
얹는 것 — 은 손 안 댄 파일이면 리빌드가 하고, 손댄 파일을 레포 것으로 덮는 건
`apps/rice/restore`다([docs/rice-seeding.md](docs/rice-seeding.md)).

터미널 룩 전환은 즉시 반영된다 — 재시작도 리빌드도 없다:

```sh
apps/rice/term                # 현재 터미널 룩 + 목록
apps/rice/term crt            # off | glow | crt (브라운관 셰이더)
```

자세한 건 [modules/shared/ghostty/README.md](modules/shared/ghostty/README.md).

## 부트스트랩 — macOS (새 머신 최초 1회)

전체 절차(Command Line Tools, gh 인증, TCC·드라이버 승인, 제거까지)는
[docs/clean-install-macos.md](docs/clean-install-macos.md)에 있다. 아래는 그중 flakes 를
켜는 닭-달걀 부분만이다. 레포를 받는 것과 첫 빌드는 GitHub 로그인이 필요하다 —
[docs/github-auth.md](docs/github-auth.md).

이 설정을 적용하면 `nix-command`와 `flakes`가 시스템 전역으로 켜진다(`nix.extraOptions`
→ `/etc/nix/nix.conf`). 그런데 닭-달걀 문제가 있다: 설정을 *적용*하려면 flake 명령을 써야
하고, 그건 이미 flakes가 켜져 있어야 한다. 그래서 **맨 처음 한 번**은 직접 flakes를
켜줘야 한다. 아래 중 하나를 고른다 — 머신당 한 번뿐이다.

1. **Nix 설치**(공식 multi-user 설치 프로그램):

   ```sh
   sh <(curl -L https://nixos.org/nix/install)
   ```

2. **첫 실행을 위해 flakes 켜기.** 아래 중 아무거나:

   - `/etc/nix/nix.conf`에 한 줄 추가(내가 쓰는 방법):

     ```sh
     echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf
     # 그다음 nix-daemon 재시작(또는 새 셸 열기):
     sudo launchctl kickstart -k system/org.nixos.nix-daemon
     ```

   - …또는 파일 수정 없이 한 명령에만 적용:

     ```sh
     export NIX_CONFIG="extra-experimental-features = nix-command flakes"
     ```

   - …또는 첫 명령에만 인라인으로 전달:

     ```sh
     nix run --extra-experimental-features 'nix-command flakes' .#build-switch
     ```

3. **빌드 + 활성화:**

   ```sh
   nix run .#build-switch
   ```

첫 switch 이후에는 nix-darwin이 `/etc/nix/nix.conf`를 직접 관리하고(이 파일은
`/etc/static/nix/`로의 심링크가 된다) flakes를 계속 켜둔다. 그래서 위 1회성 단계는 이
머신에서 다시 필요 없다.

> 이 레포는 CppNix 를 쓴다(`local.nix.implementation`, `modules/shared/nix-implementation.nix`).
> Lix 설치기로 깔아도 nix-darwin 이 데몬과 셸의 `nix` 를 CppNix 로 맞추고, 남는 차이는
> 제거 경로뿐이다. Determinate Nix 는 nix-darwin 에서 `nix.enable = false` 를 요구해 이 레포의
> `nix.settings`·`nix.gc` 가 먹지 않으므로 지원하지 않는다 — 근거는
> [docs/clean-install-macos.md](docs/clean-install-macos.md)의 "다른 설치기로 깔았을 때".

## NixOS 첫 빌드

위의 flakes 켜기 단계는 NixOS에서도 똑같이 적용된다(첫 flake 명령에
`--extra-experimental-features 'nix-command flakes'`가 필요).

그다음은 `./apps/setup`이 한다. **`nix run .#setup`이 아니라 경로로 직접 부른다** — flakes를
켜는 것이 이 레포 자신이라(`hosts/nixos/common.nix`), 갓 설치한 NixOS에서는 아직 `nix run`이
안 된다. 이 스크립트는 그래서 sh·coreutils·git·`nixos-generate-config` 말고는 아무것도
전제하지 않는다.

레포가 비공개라 GitHub 로그인이 먼저다. gh 는 아직 없으니 nixpkgs 에서 빌려 쓰고, 첫 빌드까지
이 셸 안에서 진행한다(왜 이 모양인지: [docs/github-auth.md](docs/github-auth.md)).

```sh
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#gh
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=credential.https://github.com.helper GIT_CONFIG_VALUE_0='!gh auth git-credential'
gh auth login
gh repo clone joonhoekim/nixos-config ~/nixos-config
cd ~/nixos-config
./apps/setup
```

묻는 것은 넷이고, 전부 **Nix 평가가 볼 수 없는 값**이다 — 순수 평가는 `/etc/passwd`도
`hostname`도 못 보기 때문에, 어긋나도 빌드는 성공하고 증상은 한참 뒤에 나온다:

| 묻는 것 | 왜 여기서 확인하나 |
|---|---|
| 유저명 | 지금 계정과 다르면 activation이 계정을 **하나 더** 만든다. 홈이 둘로 갈린다 |
| git user.name / email | `users/<이름>.nix`에 들어간다. 없으면 만들고, 있으면 그대로 쓴다 |
| hostname | 설치 직후 기본값 `nixos`가 그대로 굳는 사고를 막는다. 이 이름이 곧 디렉토리 이름이자 flake 타겟이다 |
| `system.stateVersion` | 이 기계가 **처음 설치된** 릴리스. 채널이 아니라 상태 호환성을 고정한다 |

만드는 것은 `users/<이름>.nix`, `hosts/nixos/<hostname>/{default.nix,identity.nix}`,
그리고 `nixos-generate-config`로 뽑은 `hardware-configuration.nix`다. CPU 벤더를 보고
`modules/nixos/{intel,amd}.nix`도 알아서 import에 넣는다. 마지막에 `git add`까지 한다 —
**flake는 git이 추적하는 파일만 본다.** 안 하면 방금 만든 호스트가 없는 것처럼 취급되고,
에러는 엉뚱한 자리에서 난다.

그다음 빌드:

```sh
./apps/build-switch --host <hostname>
```

`--host`가 필요한 건 이때 한 번뿐이다. 지금 이 기계의 `hostname`은 아직 옛 이름이라
맨손 호출이 빗나간다 — switch가 끝나면 `networking.hostName`이 디렉토리 이름으로 맞춰지고,
그 뒤로는 `nix run .#build-switch`로 충분하다. (빗나가면 `build-switch`가 있는 호스트
목록을 보여주고 멈춘다.)

### 손으로 하고 싶다면

`setup`이 하는 일은 파일 세 개를 쓰는 것뿐이다:

```sh
mkdir -p hosts/nixos/<hostname>
sudo nixos-generate-config --show-hardware-config \
  > hosts/nixos/<hostname>/hardware-configuration.nix
echo 'import ../../../users/<이름>.nix' > hosts/nixos/<hostname>/identity.nix
# default.nix 는 ../common.nix 와 ./hardware-configuration.nix 를 import 하고
# system.stateVersion 만 적는다 — 기존 호스트를 보고 베끼면 된다.
git add users hosts/nixos/<hostname>
```

`networking.hostName`은 **적지 않는다.** `flake.nix`가 디렉토리 이름에서 `mkDefault`로
박는다 — 둘을 따로 적으면 어긋날 수 있고, 어긋나도 빌드는 멀쩡히 되기 때문에 증상이
"왜 `--host`를 계속 붙여야 하지"로만 보인다.

SSH 키 인증을 쓰려면 `users/<이름>.nix`의 `authorizedKeys`에 공개키를 넣는다. 비워 두면
`openssh`는 계정 비밀번호 로그인만 받는다.

> `nix flake check`는 등록된 NixOS 호스트를 전부 평가한다. 호스트 디렉토리가 곧 목록이므로,
> 진짜 `hardware-configuration.nix`가 없는 디렉토리를 남겨두면 여기서 `fileSystems`
> assertion으로 깨진다. 빈 껍데기를 만들어 두지 말 것.

### 첫 switch 직후

**유저는 자동 생성되지만 비밀번호는 직접 설정해야 한다.** `common.nix`의 `users.users`가
계정을 선언하므로 activation이 `users/<이름>.nix`의 계정을 만들어준다 — 홈 디렉토리, 셸
zsh, `wheel`/`networkmanager`/`docker` 그룹까지 전부. 하지만 비밀번호는 레포 어디에도
선언돼 있지 않아서(`hashedPassword`/`initialPassword` 전부 null) 계정이 **잠긴 상태**로
생긴다. tuigreet 로그인도, TTY 로그인도, `su - <이름>`도 안 된다. root로 한 번 풀어준다:

```sh
passwd <이름>
```

`users.mutableUsers`가 기본값 `true`라 이렇게 잡은 비밀번호는 이후 rebuild에도 유지된다.
해시를 선언해서 이 단계를 없앨 수도 있지만(`initialHashedPassword`), 비밀번호는 레포에 두지
않는다. `./apps/doctor`가 잠긴 계정을 짚어 준다.

> root 셸에서 개발 도구가 안 보이는 건 정상이다. `modules/nixos/packages.nix`는
> home-manager의 `home.packages`로 들어가므로 그 계정의 프로필에만 깔린다. 시스템 전역
> (`environment.systemPackages`)에 있는 건 `common.nix`의 `gitFull`/`inetutils`와
> 호스트별 관찰 도구 정도다.

## 일상 사용

앱 스크립트(`apps/`)는 플랫폼 공유이고 런타임에 macOS/NixOS를 감지하므로, 같은 명령이
양쪽에서 동작한다:

```sh
nix run .#build-switch          # 새 generation을 빌드해 활성화
```

- **macOS** → 이 Mac 전용 호스트(`hosts/darwin/<hostname>/`)가 있으면 그것을, 없으면
  공용 설정(`darwinConfigurations.<arch>`, 예: `aarch64-darwin`)을 빌드·활성화.
- **NixOS** → `nixosConfigurations.<hostname>`을 활성화. 호스트는 `hostname`에서 가져오며,
  첫 switch 전에는 `nix run .#build-switch -- --host mn56`으로 덮어쓴다.
- 타겟 이름이 없는 호스트면 빌드를 시작하기 전에 멈추고 **있는 호스트 목록**을 보여준다.
- **앞에 `sudo`를 붙이지 말 것.** 스크립트는 유저 권한으로 빌드한 뒤 활성화 단계에서만
  `sudo`를 부른다. 전체를 root로 돌리면 저장소의 git 소유권 검사가 깨진다.
- 추가 플래그는 그대로 전달된다 — 예: `nix run .#build-switch -- --show-trace`.

rebuild 도구를 직접 부르려면 설정 이름을 명시한다(맨 `.#`는 hostname으로 해석돼 전용
디렉토리가 없는 Mac에서는 arch 이름의 공용 설정과 안 맞는다):

```sh
sudo darwin-rebuild switch --flake .#<호스트>   # macOS (공용 설정이면 aarch64-darwin)
sudo nixos-rebuild  switch --flake .#<호스트>   # NixOS
```

## 그 밖의 flake 앱

```sh
nix run .#build               # 빌드만, 활성화 X (평가 검증용)
nix run .#rollback            # 이전 generation으로 복구
nix run .#clean               # 구 generation GC (기본 7d; 예: `-- 14d`)
nix run .#reclaim             # macOS 전용 — 지울 것을 재서 표로 보여주고 고른 것만 지운다
                              #   `-- --list` 면 측정만. nix 세대는 .#clean 을 불러서 지운다

nix run .#setup               # 새 기계를 레포에 붙인다 (대화형). 첫 빌드 전에는
                              #   flakes 가 아직 안 켜져 있으니 ./apps/setup 으로 부른다
nix run .#doctor              # 이 기계와 이 체크아웃이 어긋났는지 본다 (고치지 않는다)
nix run .#check               # macOS 전용 — 활성화한 설정이 실제로 먹고 있는지 본다
nix run .#check-snapshot      # macOS 전용 — 상태를 떠 두고 `-- diff` 로 비교 (docs/03 §2)

nix run .#demo                # macOS 전용 — 창 관리자 실사용을 빈 워크스페이스에서 자동 재연
nix run .#rice-colors         # macOS 전용 — 벽지에서 팔레트를 뽑아 밀어 넣는다
nix run .#mac-signing-cert    # macOS 전용 — 코드 서명 신원 고정 (docs/03)
nix run .#rift-grid           # macOS 전용 — rift 포크를 빌드해 ~/.local/bin 에 깔고 서명
nix run .#miinii              # macOS 전용 — 메뉴 막대 시스템 표시·팬 제어 앱을 빌드해 ~/Applications 에 깔고 서명
```

라이싱 계열(rice-term · rice-save · rice-restore)은 위 라이싱 절과
각 스크립트 머리말 참고. 전체 목록은 `flake.nix`의 `mkApps`다.
