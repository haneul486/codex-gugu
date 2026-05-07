# 구구 피하기 (GUGU Escape)

Roblox 기반의 서울 생활형 생존 RPG 프로토타입입니다.

첫 플레이 핵심 루프는 아래 3가지입니다.

1. 서울 느낌의 거리에서 걷기
2. 비둘기 응가 피하기
3. 돈을 벌고 운동화 구매하기

## 프로젝트 구조

Rojo 기준으로 구성되어 있습니다.

```txt
src
  ReplicatedStorage
    Config
    Shared
    Remotes
    Assets
  ServerScriptService
    Managers
    Services
  StarterPlayer
    StarterPlayerScripts
      Controllers
```

## 현재 구현된 시스템

* 서버 기준 플레이어 데이터와 leaderstats
* HP, 스테미너, 돈, 현재 퀘스트 HUD
* 서버 검증 기반 달리기와 스테미너 소모/회복
* 중앙 관리 방식의 비둘기 스폰 및 상태 업데이트
* 오브젝트 풀링 기반 응가 낙하 시스템
* 응가 피격 판정과 회피 보상
* 간단한 서울 거리 맵 자동 생성
* 편의점 운동화 구매 ProximityPrompt
* 현재 목표를 알려주는 알바 사장 NPC

## Roblox Studio 확인 시점

현재가 첫 번째 Studio 확인 권장 시점입니다.

Play Solo에서 아래 항목을 확인합니다.

1. HUD에 돈, HP, 스테미너, 퀘스트가 보이는지
2. Shift 또는 모바일 Run 버튼으로 달리기가 되는지
3. 달릴 때 스테미너가 줄고, 멈추면 회복되는지
4. 거리 위 비둘기가 보이고 응가를 떨어뜨리는지
5. 응가에 맞으면 HP가 줄어드는지
6. 응가를 가까스로 피하면 돈을 받는지
7. 3번 피하면 퀘스트 보상이 지급되는지
8. 버스정류장 근처 NPC가 다음 목표를 알려주는지
9. 편의점에서 돈을 모아 운동화를 구매할 수 있는지

## 실행 방법

Rojo로 `default.project.json`을 Roblox Studio에 동기화합니다.

## 작업 규칙

* 모든 파일은 UTF-8로 작성합니다.
* 지침서, 가이드, README 성격의 문서는 한글로 작성합니다.
* 수치값은 `GameConfig`에 분리합니다.
* 비둘기와 응가는 개별 Script가 아니라 중앙 매니저에서 관리합니다.
