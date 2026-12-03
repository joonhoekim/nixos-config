# hadolint 의 Haskell 의존성 두 개가 nixpkgs 의 GHC 9.12 부트 패키지 버전을 상한으로 막아 configure 에서 멈춘다
# (Cabal-8010 "missing or private dependencies"):
#   spdx 1.1.0.1      — Cabal-syntax 범위가 3.14 를 건너뛴다(3.12 / 3.16). GHC 9.12 의 Cabal 은 3.14 를 쓴다.
#                       spdx 만 Cabal-syntax_3_16 으로 돌리면 hadolint 가 Cabal-syntax 두 벌을 끌어와 configure 가 abort 한다.
#   language-docker 16 — time <1.14 인데 GHC 9.12 는 time 1.14 를 싣는다.
# 상한만 푼다(doJailbreak). 이렇게 빌드한 hadolint 가 Dockerfile 을 정상적으로 린트하는 것까지 확인했다.
# 지우는 조건: 이 파일을 빼고 `nix build .#darwinConfigurations.<host>.pkgs.hadolint` 가 되면 지운다.
final: prev: {
  haskellPackages = prev.haskellPackages.override (old: {
    overrides = prev.lib.composeExtensions (old.overrides or (_: _: { })) (hself: hsuper: {
      spdx = prev.haskell.lib.doJailbreak hsuper.spdx;
      language-docker = prev.haskell.lib.doJailbreak hsuper.language-docker;
    });
  });
}
