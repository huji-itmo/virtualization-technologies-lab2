# Точка продолжения — лабораторная 2

Обновлено 26 ноября 2026. Начать с этого файла и TODO.md.

## Актуальный доп: клон с другим machine type — 26 ноября

Пользователь уточнил свой доп: нужен клон с другим machine type, а не диск.
Раздел 5 report.typ полностью заменён на нужное задание. Старый текст сохранён
в evidence/extra-hotplug-report-archived.typ; старые логи и диск не удалялись.

Основная VM уже q35, поэтому для реальной смены создана отдельная исходная
lab2-chipset-i440fx: 2 vCPU, 2048 МиБ, KVM, BIOS, headless serial/QGA,
VirtIO-диск /mnt/storage/lab2-chipset-i440fx.qcow2 — overlay общего fedora-base.
Успешная загрузка i440FX/PIIX подтверждена DMI, lspci, Btrfs /dev/vda3 и QGA.
После штатного выключения выполнен virt-clone в lab2-chipset-q35 с отдельным
/mnt/storage/lab2-chipset-q35.qcow2. Копия самостоятельная, без backing file,
фактически ~5,37 ГиБ. Из-за виртуальной ёмкости 20 ГиБ при свободных 9,3 ГиБ
использован только --check disk_size=off; после копирования доступно ~3,9 ГиБ.

XML клона сразу после virt-clone оставался pc-i440fx-10.2. Изменение только
machine='q35' отвергнуто из-за несовместимого pci-root. Корневой контроллер
изменён на pcie-root; старые PCI-адреса удалены для автогенерации libvirt.
После define --validate машина стала pc-q35-10.2, с шестью pcie-root-port
и SATA ICH9. BIOS и VirtIO-диск сохранены. Клон УСПЕШНО загружен, проверен
по SSH 192.168.122.110. DMI: Standard PC (Q35 + ICH9, 2009), Btrfs /dev/vda3 rw,
sshd/QGA active. Контрольный /var/tmp/chipset-proof.txt сохранился, SHA-256
44f294f5544f72ba9ad6c7820eba00d1fd5606402fd1c462e4c974759febdf3e.

Клон MAC 52:54:00:03:b3:df, UUID 3df0c4e4-f364-4bd3-a54a-cbb2849d8a03.
Источник MAC 52:54:00:bc:bb:fb, UUID fb135118-bf0e-41b9-a9ce-70f763a02df4.
Логи/XML: evidence/chipset-*. Скриншоты 53–54. Включены Ubuntu и Q35-клон;
источник i440FX, основная FIO, старый клон, Boxes и Windows выключены.
В Ubuntu терминал с SSH-проверкой Q35. /tmp/chipset-guest.py — временный
доступ к гостю через системный QGA, /tmp/chipset-convert-xml.py — генератор XML.
В Fedora QGA ограничен SELinux: для обычных сетевых команд использовать SSH.
Не создавать новые полные копии без проверки свободного места.
PDF пересобран, новый раздел 5 визуально проверен. Предыдущий доп о диске
в текущем отчёте отсутствует. Финальный срез: evidence/chipset-final-runtime.txt.

## Архив: дополнительное задание о диске 26 ноября

По просьбе пользователя выполнено горячее подключение qcow2-диска и добавлен
отдельный раздел В КОНЕЦ отчёта с полным исходным текстом выбранного задания.
Новый образ внутри Ubuntu: /mnt/storage/lab2-hotplug-512MiB.qcow2, 512 МиБ.
Подключён к основной VM GrigorevDavidVladimirovich-P3415 как virtio vdc,
serial LAB2HOTPLUG, через virsh attach-disk --live --config.
vdb оставлен прежним диском 10 МиБ. На новом vdc создана ext4 LAB2_HOTPLUG,
UUID ee3ebf03-a560-4945-bece-3dc05a9c3427, точка /mnt/lab2-hotplug.
proof.txt записан и проверен по SHA-256 до/после ПОЛНОГО shutdown/start домена.
boot_id изменился с 5de6908f-c3a6-4af5-bcef-3f64e362eeea
на 51e760af-4cc1-4413-be10-e4544caaad5f. Диск и данные сохранились.
fstab не менялся: после нового запуска ФС смонтирована вручную по UUID.
Скриншоты 51–52; логи evidence/extra-hotplug-*.txt и XML домена.
Новый диск оставлен подключённым и смонтированным; Ubuntu и основная Fedora
работают, SSH Fedora снова 192.168.122.33. В Ubuntu открыт терминал с проверкой.
При старте Ubuntu агент ещё загружался, SSH hostfwd 12223 восстановлен.
В этой сессии окружение хоста /run/user/1000, Wayland wayland-1;
для GUI использовано унаследованное окружение, без переключения десктопа.

## Продолжение 24 ноября

Работа возобновлена в изолированном Niri-десктопе. Его окружение при запуске:
`XDG_RUNTIME_DIR=/run/user/1000/cd/3389`, `WAYLAND_DISPLAY=wayland-1`, `DISPLAY=:1`.
GUI запускать с унаследованным окружением этой сессии; не переключать на
основной десктоп. virt-manager открыт здесь, консоль lab2-ubuntu доступна.
Обычный `virsh -c qemu:///session` работает. Первоначально песочница не давала
доступ к libvirt; пользователь предоставил полный доступ, повторно не спрашивать.

На старте обе внешние VM были выключены. Ubuntu запущена; SSH-проброс
127.0.0.1:12223 восстановлен через HMP hostfwd_add. Пользователь подтвердил
лабораторный пароль в чате; в файлах его нет.

Завершено:

- Прямая QEMU Fedora настроена через мастер: David Grigorev / vboxuser,
  wheel, English US, Europe/Moscow. Вход в обычную Plasma проверен.
- QEMU запускался в Ubuntu с `-display gtk -full-screen` и USB tablet.
  Скриншоты 44–46; лог evidence/qemu-fullscreen-runtime.txt. Мышью пройдены
  шаги мастера. QMP screendump не захватывает аппаратный курсор, поэтому
  отсутствие стрелки на таком снимке само по себе не доказывает проблему.
- Один перезапуск выполнен после неотвечавшего мастера. В GRUB добавлен
  no-kvmapf, затем он сохранён `sudo grubby --update-kernel=ALL --args=no-kvmapf`.
  Вывод grubby и командная строка ядра подтверждены снимками. Часть проблемы
  ввода была в слишком коротком клике: QMP press/release следует посылать
  раздельно с задержкой. Не утверждать, что причина задержки GUI доказана.
- В Fedora `sudo ip link set dev ens3 address 17:10:20:22:20:09` вернул
  Cannot assign requested address. MAC остался 52:54:00:12:34:56, интерфейс UP.
  screenshot47. Принятие MAC самим QEMU ранее проверено отдельно.
- Прямая Fedora штатно выключена через `sudo systemctl poweroff`; QEMU завершился.
- Boxes 49.1 запущен, свойства и представление списком изучены на работающей VM.
  В проверенных окнах графики не обнаружены. Состояние «Запущено» — screenshot48;
  CPU/RAM через пользовательский libvirt — screenshot49; две выборки CPU/RAM/
  дисков в evidence/boxes-monitoring-runtime.txt. net.count=0 из-за custom QEMU NIC.
  SSH в Boxes Fedora повторно проверен, evidence/boxes-ssh-recheck.txt.
  При завершении Boxes возникли GL/SPICE таймауты: текущий XML, вопреки
  старой записи ниже, включал 3D. После SIGTERM только приложению gnome-boxes
  VM штатно завершила начатое выключение; destroy не применялся.
  evidence/boxes-shutdown-diagnostics.txt. Перед повторной GUI-работой
  проверить 3D; при повторении ошибки использовать выключенное 3D.
- Физический хост Wi-Fi managed; обычный Linux-мост с ним не поддерживается
  согласно документации libvirt. NAT/virbr0 подтверждён повторно. В отчёте явно
  указано, что физический мост и другие альтернативные сети не испытывались.
- report.typ: заменена RDP-заглушка, исправлены Live-статусы, фактическая команда
  virt-install перенесена в нужный раздел; убраны инструкции-заглушки и опыт CachyOS,
  уточнены контрольные вопросы и сетевые ограничения. README/STACK-SETUP и старые
  статусы помечены/обновлены. Карта доказательств — evidence/INDEX.md.

Временные инструменты этого запуска в /tmp: lab2-direct-control.py,
lab2-direct-ui.py (QMP напрямую в Ubuntu), lab2-boxes-accessibility.py (AT-SPI
дерево Boxes через QGA). Они не нужны для обычного запуска VM.
SSH-туннель на 15906 создавался для VNC, но VNC QEMU не запускался; туннель
не использовался и завершён при уборке.

Финальные проверки завершены: основная VM после холодного запуска снова
получила 192.168.122.33. SSH ИЗ Ubuntu под vboxuser успешен, службы sshd/QGA
активны; Yandex Browser по-прежнему отсутствует после отката. Логи:
evidence/fio-ssh-from-ubuntu.txt, evidence/fio-ssh-recheck.txt, screenshot50.
PDF пересобран и визуально проверен; все рисунки настоящие PNG, ссылки на
файлы проверены. Ограничения выполнения описаны в самом отчёте.

Оставлено включённым: внешняя lab2-ubuntu и основная
GrigorevDavidVladimirovich-P3415 внутри неё. Прямая QEMU Fedora, Boxes Fedora,
клон и lab2-win10 выключены. Актуальный срез: evidence/final-runtime-2026-11-24.txt.
На текущем изолированном десктопе открыта консоль Ubuntu; в ней терминал
с успешной SSH-проверкой. При завершении работы сначала выключить внутреннюю
основную Fedora, затем Ubuntu. Пароли в проект не записывались.

## Архив состояния 12 ноября

Ниже сохранён контекст предыдущей сессии. Его «текущие» процессы и остаток
не являются актуальным состоянием 24 ноября; приоритет у раздела выше.

## Где остановились

Fedora KDE 44 успешно установлена на отдельный 10 ГиБ qcow2
`/mnt/storage/VM/Fedora-36.img` внутри Ubuntu и загружена БЕЗ ISO.
Экран первичной настройки Plasma (Begin Setup). Пользователь сообщил, что
курсор не появляется в Plasma; настройка пользователя ещё НЕ подтверждена.
Предложено освободить захват Ctrl+Alt+G, пройти Tab/Enter либо при следующем
запуске добавить USB tablet. Исправление пока не проверено.

На момент сохранения: внешний lab2-ubuntu работает, lab2-win10 выключена;
внутренние libvirt VM выключены. Прямой QEMU работает внутри Ubuntu, PID 41170
(PID временный, после перезапуска изменится). Срез: evidence/resume-runtime.txt.

Текущая команда в терминале Ubuntu:

```bash
sudo qemu-system-x86_64 \
  -enable-kvm -cpu host -smp 4 -m 4096 \
  -drive file=/mnt/storage/VM/Fedora-36.img,format=qcow2 \
  -boot c -vga virtio -display gtk \
  -nic user,model=virtio-net-pci
```

Для следующего запуска можно ДОБАВИТЬ `-device qemu-xhci -device usb-tablet`.
Не запускать второй QEMU с тем же диском одновременно. Завершить текущий
штатно через гостевое меню. Полный экран: View → Fullscreen; освобождение
захвата в этом QEMU: Ctrl+Alt+G (подтверждено заголовком окна).
После первичной настройки проверить загрузку рабочего стола, полный экран
и MAC из задания; сохранить реальные подтверждения.

## Карта стенда

Физический Linux → QEMU/KVM Ubuntu → вложенная Fedora. virt-manager — GUI,
libvirt — управление, QEMU — VM и оборудование, KVM — ускорение в ядре.
VirtualBox с вложенным KVM зависал; Ubuntu перенесена в host QEMU/KVM.
Параметр ядра no-kvmapf в Ubuntu и основной Fedora устранил наблюдавшиеся
зависания async page faults, аппаратный KVM остался включённым.
В новой прямой QEMU Fedora no-kvmapf пока НЕ настраивался.

На физическом хосте `qemu:///session`:

- lab2-ubuntu: 8 ГиБ / 10 vCPU, файлы /home/huji/VirtualMachines/lab2-ubuntu/.
- lab2-win10: Windows 10 Pro 22H2, 4 ГиБ / 4 vCPU / 40 ГиБ.
- В `qemu:///system` хоста находится другая win11. Не путать подключения.
- Настройка autoconnect virt-manager уже включает и session, и system.

Внутри Ubuntu `qemu:///system`:

- GrigorevDavidVladimirovich-P3415, ранее FIO-Р3415,
  UUID 6c5fd4ed-9348-478a-a498-4c20a221ce73, 4 ГиБ / 8 vCPU.
- GrigorevDavidVladimirovich-P3415-clone — полноценный клон, загрузка проверена.
- default/virbr0 — виртуальный мост с NAT, НЕ мост к физической LAN.
- Исходная VM ранее получала 192.168.122.33; проверять DHCP leases заново.

Внутри Ubuntu `qemu:///session` пользователя vboxuser:

- fedora-unkno, в Boxes называется Fedora KDE (installed), отдельная Fedora.
- cachyos-niri — старый неиспользуемый домен.
- Golden Fedora и FIO — разные VM. Пользователь сначала поставил браузер
  в Boxes; потом пакет отдельно установлен в FIO и выполнен её откат.

Диски внутри Ubuntu:

- /mnt/storage/fedora-base.qcow2 — общий неизменяемый установленный base ~5,4 ГиБ.
- /mnt/storage/fedora-system.qcow2 — overlay Fedora из Boxes.
- /mnt/storage/fio-r3415.qcow2 — overlay основной VM, snapshot before-browser.
- /mnt/storage/fio-extra-10MiB.qcow2 — дополнительный диск точно 10 МиБ.
- /mnt/storage/grigorev-clone.qcow2 и grigorev-clone-extra.qcow2 — копии клона.
- /mnt/storage/VM/Fedora-36.img — отдельная Fedora 44, 10 ГиБ (имя из методички).
- ISO: /home/vboxuser/Soft/Fedora-KDE-Desktop-Live-44-1.7.x86_64.iso.
- Soft — 9p с физического /home/huji/Soft, запись проверена, fstab настроен.

Свободное место при сохранении: физический /home всего 6,4 ГиБ (99% занято),
внутри Ubuntu /mnt/storage 9,8 ГиБ, корень 12 ГиБ. Физический диск ограничивает
дальнейший рост qcow2: не делать новых полных копий и не скачивать большие ISO.
Не удалять пользовательские исходные образы без согласования.

## Что уже выполнено

- Ubuntu KVM, nested KVM, CPU/RAM, Soft, диск 30 ГиБ, ISO SHA256.
- Fedora в Boxes установлена на диск, SSH работает; свойства Boxes сохранены.
- Helios SSH из Ubuntu через CONNECT proxy и forwarded SSH agent; ключ не копировался.
- Windows 10 Pro создана, NLA/RDP/firewall/QGA настроены, GUI вход из Ubuntu проверен.
- FIO создана через virt-install --import --noautoconsole; профиль fedora-unknown,
  так как Fedora 44 нет в установленной osinfo-db. Команда в evidence/create-fio-command.txt.
- FIO переименована через virsh domrename: GUI не смог из-за снимка. Снимок сохранён.
- Снимок before-browser → установка Yandex → GUI запуск → восстановление →
  rpm -q показывает package ... is not installed. Всё подтверждено кадрами.
- Клон обоих дисков создан через GUI и загрузился до рабочего стола.
- virsh list/start/autostart/reboot/shutdown/destroy продемонстрированы.
  destroy не удаляет VM. В методичке stop ошибочна, использовать shutdown/destroy.
- virt-install 5.1.0, osinfo Windows/Fedora списки сохранены и сфотографированы.
- Прямая установка QEMU в 10 ГиБ завершена, первый запуск без ISO подтверждён.

## Остаток по приоритету

1. Закончить первую настройку новой QEMU Fedora и решить невидимый курсор.
2. Сохранить полный экран QEMU. Проверить MAC 17:10:20:22:20:09 из методички:
   QEMU уже принимал адрес (evidence/qemu-direct-demo.txt), но первый октет
   multicast, поэтому не утверждать, что сеть Linux с ним работает.
   Текущая загрузка использует автоматически сгенерированный корректный MAC.
3. Мониторинг Boxes ещё не подтверждён; screenshot41 — только ресурсы.
4. Сеть: оформить проверенные NAT/virbr0 и ограничение Wi-Fi для физического моста.
5. Финальная редактура report.typ: сверить с Lab-2.pdf, убрать шаблонные,
   устаревшие и неподтверждённые фразы. Не выдавать черновик за готовый отчёт.
6. Проверить контрольные вопросы, собрать PDF и визуально просмотреть страницы.
7. Обновить README.md/STACK-SETUP.md/старые статусы: там есть устаревшее Live.

Известные недочёты report.typ: RDP-раздел всё ещё содержит шаблон про партнёра
и screenshots/07-rdp.svg вместо реального 07-rdp.png; заменить на нашу Win10.
Проверить текст QEMU до рисунка36 — он мог остаться от шаблона. Подпись рисунка36
про неподтверждённую установку устарела после успешной установки (рис42–43).
Раздел virt-install местами описывает --cdrom/--os-variant, а реально был --import
и --osinfo; переписать по evidence/create-fio-command.txt. Объяснение реальной
команды уже добавлено выше в разделе снимков — перенести в правильный раздел.

## Инструменты продолжения

- python3 lab2-guest.py 'команда' — root-команда в Ubuntu через host QGA.
- python3 lab2-fedora-ssh.py --host IP --port 22 'команда' — SSH в FIO через Ubuntu.
  По умолчанию helper идёт в Boxes Fedora на 127.0.0.1:12224 внутри Ubuntu.
- --sudo у SSH helper требует LAB2_SUDO_PASSWORD в окружении; пароль не хранить в файлах.
- python3 lab2-win10.py 'PowerShell' — QGA Windows.
- После холодного старта Ubuntu восстановить SSH forward, если его нет:

  ```bash
  virsh -c qemu:///session qemu-monitor-command lab2-ubuntu --hmp \
    'hostfwd_add hostnet0 tcp:127.0.0.1:12223-:22'
  ```

- start-lab.sh УСТАРЕЛ: сам запускает Golden Fedora; не вызывать без проверки.
- configure-fedora-kvm.py — старый Live-конфиг, не применять к установленной VM.
- Прокси хоста 127.0.0.1:12334; из Ubuntu 10.0.2.2:12334.
  Для FIO relay lab2-proxy-relay.py слушает 192.168.122.1:12334; процесс после
  reboot не сохраняется, сейчас relay не слушает. При необходимости запустить
  внутри Ubuntu отдельным фоновым процессом. Не нужен для локальной проверки.
- RDP-GUIDE.md — адрес из Ubuntu 10.0.2.2:13389, пользователь LAB2-WIN10\\vboxuser.
  С физического хоста 127.0.0.1:13389. Проброс Win10 постоянный.
- typst compile report.typ report.pdf — сборка текущего черновика.

## Скриншоты этой сессии

17 установка браузера; 18 запуск в Boxes; 19 снимок; 20 RPM до отката;
21 браузер в нужной VM; 22 отсутствие пакета после отката; 23 процесс клонирования;
24 список с клоном; 25 клон загрузился; 26 диск10МиБ; 27 CPU; 28 RAM;
29 list; 30 start/autostart; 31–32 reboot/shutdown; 33–34 destroy и итог;
35 qemu-img; 36 QEMU Live; 37 план установки; 38 процесс; 39 Windows osinfo;
40 Fedora osinfo; 41 Boxes ресурсы; 42 успешная установка; 43 загрузка без ISO.
Все сохранены в screenshots/, нужные кадры вставлены в report.typ.

Следующему агенту: пользователь спешит, предпочитает короткие конкретные шаги
и сам присылает GUI-скриншоты. Сохранять присланные подтверждения в проект,
обновлять report.typ и TODO. Не просить повторно разрешения на уже согласованную
работу. В этой точке пользователь просит паузу — продолжать практику после его возврата.
