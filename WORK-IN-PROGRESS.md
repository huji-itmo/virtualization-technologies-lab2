# Текущая работа — 2026-11-12

Архив промежуточного состояния. Эта запись предшествует завершению установки
прямой QEMU Fedora, RDP-проверке, снимку, откату и клонированию.
Не использовать её незавершённые планы как текущие статусы:
см. [RESUME.md](RESUME.md) и [TODO.md](TODO.md).

Пользователь попросил TODO и приступить к оставшимся пунктам лабы; затем отдельно попросил Windows 10 в virt-manager для RDP. Работа продолжается, не объявлять всю лабу законченной.

## Что уже сделано в этой итерации

- TODO.md создан и отмечается по доказательствам.
- В Ubuntu установлены virt-manager 5.1.0, virt-install/virtinst 5.1.0, gnome-connections и freerdp3-x11. Служба libvirtd активна, группы пользователя проверены.
- Soft восстановлена через 9p, добавлена в конфигурацию lab2-ubuntu и /etc/fstab. Запись из Ubuntu проверена с хоста. Файлы host /home/huji/Soft ↔ guest /home/vboxuser/Soft.
- Списки ОС сохранены в evidence/os-all.txt, os-windows.txt, os-fedora.txt.
- ISO Fedora сверена с CHECKSUM mirror.yandex.ru, SHA256 совпадает.
- Helios проверен ИЗ Ubuntu через SSH с agent forwarding и HTTP CONNECT через прокси хоста; evidence/helios-from-ubuntu.txt и screenshots/06-helios.png. Boxes 49.1 не поддерживает remote connections: https://help.gnome.org/gnome-boxes/ . Приватный ключ хоста в Ubuntu не копировался.
- Создан /mnt/storage/VM/Fedora-36.img 10G, напрямую запущен QEMU с KVM и MAC 17:10:20:22:20:09, QMP проверен и процесс завершён командой quit. evidence/qemu-direct-demo.txt (внутри большой vlan-table). Этот диск пока БЕЗ ОС. Полноэкранный запуск и установка ОС на него ещё нужны.
- Fedora KDE УСТАНОВЛЕНА Anaconda на /mnt/storage/fedora-system.qcow2 (20G), успешно загружена БЕЗ ISO. root=/dev/vda3 btrfs, SELinux Enforcing, no-kvmapf. evidence/fedora-installed-runtime.txt и fedora-installed-before-boot.txt. Backend Anaconda подтвердил все 42 шага Complete, хотя UI застряла Finalizing; установка успешно завершена. Был штатный shutdown, затем отключены kernel/initrd/cmdline прямой Live-загрузки и ISO в XML, теперь boot=hd.
- В установленной Fedora создан vboxuser (wheel), SSH-ключи Ubuntu и хоста добавлены, sshd и QEMU Guest Agent активны. После установки сделан restorecon /etc/ssh и /home/vboxuser.
- Первый запуск Plasma Setup пропущен документированным флагом /etc/plasma-setup-done (пользователь создан заранее), plasma-setup.service disabled; display-manager перезапущен, обычный greeter видит vboxuser. Таймзона Europe/Moscow.

## Текущие VM и доступ

Хост: libvirt qemu:///session.

- lab2-ubuntu: работает, 8GiB/10vCPU. Host SSH 127.0.0.1:12223 → Ubuntu:22 добавлен HMP hostfwd_add hostnet0 (ДИНАМИЧЕСКИ, после cold start надо восстановить, start-lab.sh пока не делает).
- Внутри Ubuntu user libvirt qemu:///session: fedora-unkno, Fedora KDE installed, 4GiB/8vCPU, диск /mnt/storage/fedora-system.qcow2. Через custom QEMU netdev hostfwd: Ubuntu 127.0.0.1:12224 → Fedora:22. NIC virtio-net-pci explicit bus=pcie.0,addr=0x10 (автоадрес конфликтовал с VGA). GL/3D выключены, screendump теперь работает.
- lab2-win10: новая Windows 10 PRO в процессе завершения первого запуска, 4GiB/4vCPU, диск /home/huji/VirtualMachines/lab2-win10/win10.qcow2 40G. Внешний хост, не внутри Ubuntu. Создана из имеющегося Windows10 ISO, image index 6; активация не выполнялась. Seed /tmp/lab2-win10-seed.iso содержит приватный Autounattend.xml, НЕ копировать его в проект. Original Windows 10 Home VirtualBox не тронута. Пробная flattened-копия Home была удалена через VBoxManage closemedium только по UUID новой копии после выяснения Home/RDP ограничения.

Пользователь сообщил пароль Ubuntu ранее. Он используется для лабораторных локальных vboxuser в Fedora/новой Windows; пароль не хранить в проекте. Для sudo helper читать LAB2_SUDO_PASSWORD из окружения.

Команды:

- python3 lab2-guest.py 'команда' — ROOT Ubuntu через QGA.
- python3 lab2-guest.py --fedora 'команда' — QGA Fedora: SELinux ограничивает root-процесс virt_qemu_ga_t; для админских действий использовать SSH.
- python3 lab2-fedora-ssh.py 'команда' — SSH через -J vboxuser@127.0.0.1:12223 в Fedora 127.0.0.1:12224.
- LAB2_SUDO_PASSWORD=... python3 lab2-fedora-ssh.py --sudo 'команда' — sudo в Fedora.
- ssh -p12223 vboxuser@127.0.0.1 — Ubuntu с ключом хоста.
- python3 lab2-input.py type 'текст' / key ctrl+alt+t / click x y width height — ввод во вложенную Fedora через QMP. Генерация программы проверена после исправления backslash на chr(92).
- python3 lab2-input.py --host-domain lab2-ubuntu|lab2-win10 ... — ввод в VM на хосте.
- Скрин Fedora: python3 lab2-guest.py 'sudo -u vboxuser env XDG_RUNTIME_DIR=/run/user/1000 virsh -c qemu:///session screenshot fedora-unkno /home/vboxuser/Soft/fedora-screen.png' → читать /home/huji/Soft/fedora-screen.png.
- Скрин Ubuntu/Win: virsh -c qemu:///session screenshot lab2-ubuntu|lab2-win10 /tmp/имя.png.
- Wayland: niri msg windows; virt-manager окна host id14 Ubuntu, есть окно Windows (уточнить). niri msg action screenshot-window --id ... --path /tmp/...png. Сначала наблюдать актуальный экран, затем вводить. Запуск приложений медленный; первые символы теряются, если печатать до появления терминала.

## Windows provisioning

В корне windows10-setup.ps1, его копия в seed ISO. FirstLogonCommand должен запустить его автоматически: включение RDP + firewall, установка драйвера vioserial и QEMU agent. Serial driver extracted по HTTP Range из официального virtio ISO (vioser.inf/sys/cat). MSI официальный latest-qemu-ga. Ключи активации не использовались.

Custom network hostfwd 127.0.0.1:13389 → Windows:3389; e1000e bus=pcie.0 addr=0x10. Из Ubuntu RDP адрес 10.0.2.2:13389 (10.0.2.2 — хост). Проверять QGA: virsh -c qemu:///session qemu-agent-command lab2-win10 '{"execute":"guest-ping"}'. Если script не сработает, диагностировать через консоль/seed C:\Lab2\setup.log. После успеха отключить seed ISO и удалить только приватные временные файлы; не оставлять зависимость VM от /tmp.

## Ближайшие шаги

1. Завершить вход в установленную Fedora (последним действием отправлены пароль и Enter в greeter, затем запрошен loginctl; exec session86902 ещё надо прочитать). Проверить Plasma Wayland и скриншот.
2. Дождаться Windows OOBE/первого входа, QGA, проверить WindowsProductName=Pro, RDP через GNOME Connections/FreeRDP из Ubuntu, скрин.
3. Основная оставшаяся практика: FIO-Р3415, диск10MiB, snapshots + Yandex Browser + rollback, virsh controls/clone, virt-install отдельной VM, прямой QEMU installed/fullscreen.
4. Предлагаемый способ экономии диска: остановить Golden Fedora, переименовать её qcow2 в immutable /mnt/storage/fedora-base.qcow2, создать независимые qcow2 overlays Golden/FIO. Не запускать VM на writable backing file одновременно! Снимки делать на FIO overlay после создания базового слоя, лучше offline disk snapshot (без 4GiB RAM файла). Старый snapshot от2026-10-29 относится к Live/старому диску, не откатывать его.
5. Для FIO предпочтительно system libvirt ВНУТРИ Ubuntu: можно подключить сеть bridge virbr0 (default NAT bridge); root libvirt уже работает. Скопировать XML Golden с новым UUID/name, убрать custom qemu network и добавить interface source bridge=virbr0, изменить serial log пути с /home/vboxuser на /mnt/storage, убрать source runtime paths у channels, обеспечить libvirt-qemu доступ к images. Полный мост к физической LAN не проверен: хост Wi-Fi, sudo хоста требует пароль, не менять физическую сеть без необходимости.
6. Для задачи virt-install и установки в 10GiB QEMU-диск можно установить Fedora Minimal через network kickstart (официальный Fedora/Yandex installer tree, 2GiB RAM/2vCPU), оставляя основную KDE. Это пока ПЛАН, не выполнено. Затем использовать установленный 10G диск для fullscreen QEMU и точного MAC из методички (MAC multicast — фактически валидность гостем проверять, QEMU его принимает).
7. Привести README/STACK-SETUP/start-lab/report к текущему installed стеку. configure-fedora-kvm.py — историческая Live-конфигурация, сейчас не запускать: вернёт Live kernel/cmdline.

## Временные процессы/файлы

- Отдельный SSH agent /tmp/lab2-ssh-agent.sock, PID в /tmp/lab2-ssh-agent.env; создан для Helios forwarding. После окончания убрать agent, не исходный пользовательский.
- /tmp/lab2-proxy-connect.py на хосте: CONNECT через127.0.0.1:12334; /home/vboxuser/lab2-proxy-connect.py в Ubuntu: CONNECT через10.0.2.2:12334.
- Downloads virtio full ISO были остановлены, /tmp/lab2-virtio-win.iso — неполная копия, не использовать; драйверы корректно извлечены remoteISO reader в /tmp/lab2-extract-virtio.py (pycdlib в /tmp/lab2-python).
- Запущенных установщиков нельзя перезапускать по одному таймауту наблюдения; проверять текущие VM, процессы и логи.
