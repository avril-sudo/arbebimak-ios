# arbebimak для iOS

iOS-приложение (SwiftUI), повторяющее внешний вид и анимации лоадера **arbebimak** из `C:\Users\Professional\Desktop\Новая папка`:
тёмный фон `#0D0D0D`, подпись Rubik, чиби-спрайты с переливом, кнопка `inject` с обводкой `#9E8CFF` и все четыре состояния
(`waiting for csgo` → `inject` → `injecting` → `injected`).

> Это именно **тематическое приложение**: iOS не умеет запускать `csgo.exe` и инжектить DLL, поэтому кнопка `inject`
> проигрывает те же состояния и анимации, что и оригинал, но ничего не инжектит. Логика-заглушка: через 2.4 с после
> запуска «игра находится» (`waiting for csgo` → кнопка), нажатие `inject` крутит спрайты 2 с и переводит в `injected`,
> тап по `injected` возвращает кнопку.

## Быстрый просмотр без сборки

Откройте `preview/index.html` в браузере — это точная HTML-реплика экрана (те же тайминги, шрифты и картинки).
Клик по `inject` запускает анимацию.

## Почему нет готового `.ipa` в папке

`.ipa` — это скомпилированный и упакованный бинарник для iOS. Его собирает только тулчейн Apple (Xcode на macOS).
На Windows скомпилировать iOS-таргет нельзя, поэтому в проекте лежит всё для сборки в один шаг:

- `project.yml` — спецификация проекта для XcodeGen (генерирует `.xcodeproj`);
- `.github/workflows/build-ipa.yml` — облачная сборка `.ipa` на macOS-раннере GitHub Actions;
- `scripts/build-ipa.sh` — та же сборка одной командой на Mac.

## Сборка `.ipa` без Mac (GitHub Actions)

1. Создайте пустой репозиторий на GitHub (например, `arbebimak-ios`).
2. Запушьте туда проект:

   ```bash
   cd arbebimak-ios
   git remote add origin https://github.com/<ваш-ник>/arbebimak-ios.git
   git push -u origin main
   ```

   (если репозиторий ещё не инициализирован: `git init -b main && git add -A && git commit -m "arbebimak ios"`).

3. Откройте **Actions → Build IPA → Run workflow** (или просто дождитесь сборки после пуша).
4. После завершения скачайте артефакт **`Arbebimak-unsigned-ipa`** — внутри архива лежит `Arbebimak.ipa`.

Сборка не подписана (`CODE_SIGNING_ALLOWED=NO`), поэтому установить файл можно только после подписи вашим Apple ID:
Sideloadly, AltStore / SideStore (бесплатный Apple ID — 7 дней на установку) или TrollStore (постоянно, если версия iOS
поддерживается). Либо соберите подписанный архив в Xcode (ниже).

## Сборка на Mac

Нужны Xcode и XcodeGen (`brew install xcodegen`).

**Быстрый путь — unsigned IPA:**

```bash
./scripts/build-ipa.sh
# → Arbebimak.ipa в корне проекта
```

**Через Xcode (подписанный IPA / запуск на устройстве):**

```bash
xcodegen generate
open Arbebimak.xcodeproj
```

В Xcode выберите таргет **Arbebimak → Signing & Capabilities**, укажите свою команду (Team) и при необходимости
смените Bundle Identifier (по умолчанию `com.arbebimak.loader`). Запуск на устройстве — кнопкой Run. Для `.ipa`:
**Product → Archive → Distribute App → Development / Ad Hoc**.

## Что внутри

```
arbebimak-ios/
├─ project.yml                     XcodeGen-проект (iOS 16+, iPhone, portrait)
├─ .github/workflows/build-ipa.yml сборка unsigned .ipa в GitHub Actions
├─ scripts/build-ipa.sh            сборка unsigned .ipa на macOS
├─ scripts/make_icon.py            генерация иконки 1024×1024 из chibi PNG
├─ preview/index.html              HTML-превью один-в-один
└─ Arbebimak/
   ├─ ArbebimakApp.swift           точка входа (@main)
   ├─ ContentView.swift            состояния и раскладка
   ├─ SpriteTimeline.swift         порт таймлайна спрайтов из C++
   ├─ ChibiSprite.swift            спрайт: сдвиг, blur, fade
   ├─ StatusText.swift             волновой текст и пульсация «injected»
   ├─ InjectButtonStyle.swift      кнопка inject (обводка, заливка при нажатии)
   ├─ Theme.swift                  палитра, размеры, шрифты
   ├─ Assets.xcassets/             иконка, два чиби, AccentColor, LaunchBackground
   └─ Resources/                   Rubik-Regular.ttf, Rubik-SemiBold.ttf
```

## Соответствие оригиналу

| Параметр | Win32-лоадер (`src/main.cpp`) | iOS-версия |
|---|---|---|
| Фон | `RGB(13,13,13)` | `Palette.background` / `LaunchBackground` |
| Акцент | `RGB(158,140,255)` | `Palette.accent` (`#9E8CFF`) |
| Подпись | `arbebimak`, Rubik, 15 px, центр y=16 | `Metrics.labelY = 16`, `.rubik(15)` |
| Спрайт | высота 116, центр y=128, chibi 1 ↔ chibi 2 | `ChibiSprite`, `spriteCenterY = 128` |
| Цикл | 1.6 с: hold 1.06, up 0.27, down 0.27 | `SpriteTimeline` (те же числа, `smootherstep`) |
| Сдвиг/блюр | `±30 px`, blur до 7, alpha `(1-p^1.8)·clamp((1-p)/0.1)` | `ChibiSprite` |
| Кнопка | 200×56, радиус 5, обводка 2 px, текст 28 px | `InjectButtonStyle` |
| Заливка кнопки | акцент, текст `#0D0D0D` при hover | при нажатии (press) |
| `waiting for csgo` / `injecting` | посимвольная волна: amp 3, freq 6, шаг 0.4 | `WaveText` |
| `injected` | цвет белый ↔ акцент, `sin(t·4)` | `PulseText` |
| Шрифты | Rubik-Regular / Rubik-SemiBold | оба встроены, `UIAppFonts` |

## Настройки

- **Bundle ID / имя / версия** — `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`, `CFBundleDisplayName`).
- **Иконка** — `Arbebimak/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` (генерируется
  `python scripts/make_icon.py <chibi.png> <out.png>`).
- **Цвета и размеры** — `Arbebimak/Theme.swift`.
- **Тайминги анимации** — `Arbebimak/SpriteTimeline.swift`.
- **Длительности симуляции** — `ContentView.swift` (`2.4` — «поиск игры», `2.0` — «инъекция»).

## Требования

- iOS 16.0+, только iPhone, портретная ориентация.
- Для сборки: Xcode 15+ и XcodeGen 2.38+ (на macOS) либо GitHub Actions (macOS-раннер `macos-latest`, XcodeGen ставится в workflow).
- Раннер `macos-14` в GitHub Actions выведен из поддержки — в workflow используется `macos-latest` (на декабрь 2026 это `macos-26-arm64`).
