# Titanex VPN для Mac с Apple Silicon

Нативный проект SwiftUI для macOS 13+ и процессоров Apple Silicon (M1 и новее). Это первая версия проекта: **она пока не собиралась Xcode и не проверялась на Mac**, включая работу VPN, DNS, IPv6 и сетевой безопасности.

## Что подготовлено

- Интерфейс с разделами «Главная», «Серверы», «Тарифы» и «Настройки».
- Регистрация Mac как отдельного устройства через `https://titanexx.shop/titan-api`, хранение токена в Keychain, получение назначенной устройству подписки и каталога тарифов.
- Выбор серверов VLESS/VMess из назначенной текстовой или Base64-подписки и подготовленный запуск Packet Tunnel через Swift-пакет [SwiftyXrayKit 2.0.0](https://github.com/dima-u/SwiftyXrayKit/tree/2.0.0), зафиксированный по commit `3c5405521ae547de110f6ea65df00b1c05f6a0bc`.
- Профили и entitlement-файлы для приложения и расширения, а также ручной GitHub Actions workflow `.github/workflows/macos-build.yml`.

Перед подключением клиент заново проверяет назначение. Ссылка передаётся расширению через `startTunnel(options:)`, не сохраняется в системной конфигурации VPN и используется для создания временного конфига в контейнере расширения. Конфиг удаляется при штатной остановке и перед следующим запуском; в случае аварийного завершения может оставаться до следующего запуска. Автоподключение не настроено. При отзыве сервером активное соединение прерывается после обновления состояния в приложении или при истечении указанного срока, а не мгновенно.

Покупка и продление через приложение, подтверждение платежей для macOS, пинг серверов, форматы JSON/YAML и протоколы помимо VLESS/VMess не реализованы. Каталог тарифов доступен только для просмотра.

## GitHub Actions

1. Поместите папки `macos/` и `.github/workflows/macos-build.yml` в приватный GitHub-репозиторий. Не загружайте `rollout-*`, сертификаты и файлы профилей.
2. Откройте **Actions → macOS Apple Silicon build → Run workflow**.
3. По умолчанию задание соберёт неподписанный `TitanexMac.app` для ARM64 и загрузит ZIP `TitanexMac-arm64-unsigned`. Это артефакт проверки компиляции, не готовый дистрибутив: Network Extension требует подписи и разрешений, а Gatekeeper может блокировать запуск.
4. Опция `signed_app` дополнительно пытается создать **development-сборку** при наличии сертификата и двух профилей. Для неё предусмотрены GitHub Secrets:
   - `MACOS_CERTIFICATE_P12_BASE64` — Base64 сертификата Apple Development вместе с закрытым ключом;
   - `MACOS_CERTIFICATE_PASSWORD` — пароль сертификата;
   - `MACOS_APP_PROFILE_BASE64` — Base64 macOS development provisioning profile приложения;
   - `MACOS_EXTENSION_PROFILE_BASE64` — Base64 отдельного macOS development profile Packet Tunnel.

Оба профиля должны принадлежать одной Apple Developer Team, иметь явные Bundle ID и entitlement `packet-tunnel-provider`; ID расширения должен быть `<ID приложения>.PacketTunnel`. Workflow получает имена и UUID из профилей. Профили iOS не заменяют профили macOS. Успешная development-сборка появится как `TitanexMac-arm64-development`; она не нотаризована и не является готовым публичным релизом. Оба артефакта хранятся 7 дней.

Для сохранения сертификата в GitHub Secret можно локально скопировать Base64 командой `base64 -i /путь/к/файлу | pbcopy`. Секреты и профиль нельзя отправлять в чат или коммитить.

## Подпись и распространение

Текущий проект использует **app extension** с entitlement `packet-tunnel-provider`, а не macOS System Extension. Его предполагаемый путь — разработка и Mac App Store с разрешёнными Apple правами; конкретные возможности подписания и установки необходимо проверить в вашем аккаунте. Для распространения вне Mac App Store может потребоваться отдельная реализация Network System Extension, entitlement `packet-tunnel-provider-systemextension`, Developer ID и нотариализация. Обычная сборка ZIP/DMG сама по себе их не заменяет. См. [Apple: Network Extensions Entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.networking.networkextension) и [TN3134](https://developer.apple.com/documentation/technotes/tn3134-network-extension-provider-deployment).

GitHub Actions ещё не запускался: подключённый репозиторий и профили Apple в этой среде не предоставлены. Пакет SwiftyXrayKit скачивает бинарный XCFramework размером около 331 МБ; контрольная сумма проверяется Swift Package Manager. При подготовке проекта контрольная сумма архива вручную совпала с указанной поставщиком; наличие `macos-arm64_x86_64` подтверждено. Это не заменяет сборку и проверку на M1.
