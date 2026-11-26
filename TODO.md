# Лабораторная 2 — план завершения

Лабораторная работа сдана 26 ноября 2026. Задача завершена.

Точка быстрого продолжения: [RESUME.md](RESUME.md).

`[x]` — выполнено и подтверждено; `[ ]` — требуется выполнение или проверка.

VM `FIO-Р3415` переименована в `GrigorevDavidVladimirovich-P3415`
командой `virsh domrename`; UUID и снимок `before-browser` сохранены
(evidence/vm-renamed.txt). Ниже и в ранних логах может встречаться исходное имя.

## Основа

- [x] Запустить Ubuntu под KVM в virt-manager: 8 ГиБ RAM, 10 vCPU, SVM.
- [x] Запустить вложенную Fedora KDE Live с KVM: 4 ГиБ RAM, 8 vCPU, Plasma / Wayland.
- [x] Проверить `query-kvm`, команды внутри Fedora и реакцию GUI на клавиатуру.
- [x] Установить Fedora на постоянный диск 20 ГиБ и загрузить без ISO (evidence/fedora-installed-runtime.txt).

## Подготовка Ubuntu — 1–4

- [x] Подключить дополнительный диск 30 ГиБ.
- [x] Сохранить актуальные подтверждения CPU, виртуализации и дисков (screenshots/14-ubuntu-tools-and-share.png).
- [x] Восстановить общую папку `Soft` через 9p; запись из Ubuntu проверена на хосте (evidence/ubuntu-tools-and-share.txt).
- [x] Зафиксировать ISO и источник mirror.yandex.ru: SHA-256 совпала с опубликованной CHECKSUM (evidence/fedora-iso-sha256.txt).

## GNOME Boxes — 4.1–4.11

- [x] Установить Boxes, создать VM, подключить ISO и загрузить Live-систему.
- [x] Зафиксировать свойства и доступные показатели: screenshots/41, 48–49, evidence/boxes-monitoring-runtime.txt. В проверенных окнах Boxes 49.1 графики не обнаружены; CPU/RAM/диск получены через libvirt, net.count=0.
- [x] Проверить Helios из Ubuntu через SSH и HTTP CONNECT-прокси (evidence/helios-from-ubuntu.txt). Boxes 49.1 не поддерживает удалённые подключения; ограничение требуется отразить в отчёте.
- [x] Проверить конфигурацию сети и оформить ограничение: физический хост использует Wi-Fi managed, обычный мост с ним не поддерживается согласно документации libvirt. В стенде проверен NAT/virbr0 и проброс портов; физический мост не настроен (evidence/network-recheck-2026-11-24.txt).
- [x] Создать Windows 10 Pro в virt-manager: lab2-win10, 4 ГиБ / 4 vCPU / 40 ГиБ, гостевой агент и RDP включены.
- [x] Проверить RDP из Ubuntu к Windows 10 Pro через FreeRDP; screenshots/07-rdp.png, evidence/rdp-live-session.txt.

## QEMU — 5–11

- [x] Проверить QEMU и доступность KVM внутри Ubuntu.
- [x] Создать отдельный qcow2-образ 10 ГиБ и выполнить прямой запуск QEMU с KVM; лог evidence/qemu-direct-demo.txt.
- [x] Проверить установку/загрузку постоянной ОС через QEMU: screenshots/42-qemu-install-success.png и screenshots/43-qemu-disk-first-boot.png, запуск без -cdrom с -boot c.
- [x] Завершить настройку и проверить полноэкранную Plasma (screenshots/44–46, evidence/qemu-fullscreen-runtime.txt). USB tablet управляет мастером. MAC из методички принят QEMU; Linux отвергает его назначение с Cannot assign requested address (screenshots/47). no-kvmapf сохранён через grubby.

## virt-manager / libvirt — 12–28

- [x] Установить virt-manager внутри Ubuntu, проверить службы и группы.
- [x] Создать VM `FIO-Р3415` (ныне GrigorevDavidVladimirovich-P3415), показать конфигурацию и дополнительный диск 10 МиБ (screenshots/26-extra-disk-10MiB.png).
- [x] Зафиксировать настройки и мониторинг virt-manager: screenshots/26–28 (диск/CPU/RAM), screenshots/21-yandex-virt-manager.png (график CPU).
- [x] Создать снимок установленной ОС: before-browser, выключенная FIO-Р3415 (evidence/fio-snapshot-runtime.txt).
- [x] Установить Yandex Browser и проверить запуск (screenshots/21-yandex-virt-manager.png).
- [x] Откатить снимок и подтвердить отмену изменений: rpm сообщает, что пакет не установлен (screenshots/22-yandex-after-rollback.png).
- [x] Описать режимы и разграничить результаты: проверен NAT через virbr0; физический мост и изолированные сети не испытывались. Пояснение в report.typ, актуальная конфигурация в evidence/network-recheck-2026-11-24.txt.
- [x] Показать `virsh list/start/shutdown/reboot/destroy/autostart` и корректный аналог ошибочной команды `virsh stop` из методички (screenshots/29–33, пояснение в report.typ).
- [x] Выполнить клонирование VM и проверить конфигурацию клона: screenshots/24-clone-created.png, screenshots/25-clone-running.png, evidence/clone-runtime.txt.

## virt-install — 29–37

- [x] Установить virt-install внутри Ubuntu.
- [x] Сохранить полный список ОС и отдельные списки Windows/Fedora через osinfo-query.
- [x] Создать VM через virt-install: FIO-Р3415, команда evidence/create-fio-command.txt; фактическая команда --import/--osinfo и объяснение параметров находятся в разделе virt-install.
- [x] Проверить её запуск в фоне: --noautoconsole, состояние running (evidence/fio-snapshot-runtime.txt).
- [x] Настроить SSH в установленной Fedora и подключиться из Ubuntu; пользователь vboxuser, службы SSH и QEMU Guest Agent активны.

## Отчёт

- [x] Сопоставить пункты с реальными подтверждениями: evidence/INDEX.md.
- [x] Сделать сдаваемый PDF самодостаточным: результаты включены в текст, отсылки к рабочей папке evidence и метки «Шаги …» убраны; шрифты и изображения встроены.
- [x] Заменить используемую SVG-заглушку RDP на PNG, заполнить результат kvm-ok; все рисунки отчёта используют PNG.
- [x] Исправить устаревшие Live-статусы, RDP и virt-install; явно описать переход с VirtualBox на KVM и ограничения стенда.
- [x] Проверить все девять контрольных вопросов; уточнить KVM_RUN, vhost, критерии виртуализации, вложенные структуры и снимки RAM.
- [x] Собрать report.pdf и визуально просмотреть страницы; проверить все PNG и отсутствие выходящего за край страницы текста. Ограничения методички явно описаны в отчёте.

Проверки завершены 24 ноября 2026; карта подтверждений — evidence/INDEX.md.
Физический мост не выполнен, встроенные графики Boxes не подтверждены:
в отчёте указаны проверенные альтернативы. Требуемый multicast MAC отвергнут Linux.
Это документированные ограничения, а не положительные результаты этих проверок.

## Архив: ранее выбранный доп о диске — 26 ноября

Пользователь уточнил назначенное задание: этот доп заменён в отчёте на
клонирование со сменой machine type. Старые результаты сохранены отдельно.

- [x] Подключить новый qcow2 512 МиБ к работающей основной VM через attach-disk --live --config. Использован vdc, поскольку vdb занят диском 10 МиБ.
- [x] Проверить тот же boot_id до/после hotplug, создать ext4, смонтировать и записать proof.txt.
- [x] Полностью выключить и снова запустить домен; подтвердить новый boot_id, сохранение диска, UUID и SHA-256 файла.
- [x] Добавить в конец report.typ отдельный раздел с полным текстом задания, командами и screenshots/51–52; собрать и проверить PDF.

## Актуальный доп: клонирование со сменой machine type

Пользователь завершил опыт на my-q35-clone: источник i440FX и клон Q35
проверены через virsh console, снимки 55–59 включены в отчёт. Текущий текст
описывает этот запуск; прежние SSH-проверка и контрольный файл оставлены в архиве.

- [x] Подготовить отдельную исходную Fedora на i440FX, проверить загрузку и сохранить контрольный файл.
- [x] Выключить исходную VM и выполнить virt-clone; проверить отдельный диск, новый UUID/MAC и исходный machine type клона.
- [x] Изменить machine на q35; зафиксировать отказ при старом pci-root, исправить root-контроллер и PCI-адреса.
- [x] Запустить Q35-клон, проверить DMI Q35 + ICH9, PCI-устройства, корневую Btrfs, SSH и сохранность файла.
- [x] Заменить раздел 5 отчёта полным текстом нужного задания, ходом выполнения и объяснением рисков смены chipset; screenshots/53–54.
- [x] Пересобрать report.pdf, проверить XML/UUID/MAC и SHA-256, визуально просмотреть страницы нового раздела.
