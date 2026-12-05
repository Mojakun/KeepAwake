<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | **한국어** | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

Mac이 잠자기 상태로 전환되지 않도록 하는 macOS 메뉴 막대 앱입니다.

- 클릭: 잠자기 방지 켜기 / 끄기
- 오른쪽 클릭(또는 Option / Control-클릭): 메뉴 — 정해진 시간 동안 켜기, 계속 켜기, 로그인 시 실행, 업데이트 확인, 종료

덮개를 닫거나 직접 Mac을 잠자기 상태로 전환하면 막을 수 없습니다(macOS의 제한).

## 다운로드

**[⬇ KeepAwake.dmg 다운로드](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)**(최신 버전) 후 열어서 `KeepAwake`를 `Applications`(응용 프로그램) 폴더로 드래그하세요. 릴리스 노트: [최신 릴리스](https://github.com/Mojakun/KeepAwake/releases/latest)

이 앱은 Apple의 공증을 받지 않았기 때문에 처음 열 때 macOS가 차단합니다(Apple이 악성 코드 여부를 확인할 수 없다는 메시지가 표시됩니다). 대화상자를 닫은 다음 **시스템 설정 → 개인정보 보호 및 보안**을 열고 **그래도 열기**를 클릭하세요. 자세한 단계는 릴리스 노트에 있습니다.

### 업데이트

KeepAwake는 시작할 때와 그 이후 하루에 한 번 정도 새 버전이 있는지 확인합니다. 새 버전이 있으면 메뉴에 **새 버전 x.y.z 사용 가능…**이(가) 표시되며, 선택하면 릴리스 페이지가 열립니다. 새 DMG를 다운로드하여 앱을 교체하세요. **업데이트 확인…**로 직접 확인하거나 **자동으로 업데이트 확인**를 끌 수도 있습니다.

확인할 때 앱은 GitHub API(`api.github.com`)에 이 저장소의 최신 릴리스를 요청합니다. 사용자나 Mac에 관한 정보는 보내지 않지만, 다른 웹사이트와 마찬가지로 GitHub는 요청의 IP 주소를 볼 수 있습니다.

## 개발

소스에서 빌드하기, 테스트, 릴리스 절차는 [영어 README](../../README.md#building-from-source)를 참고하세요.

## 라이선스

MIT
