# Состояние вложенной виртуализации — 2026-11-12

Историческая запись. Актуализация 24 ноября 2026: Ubuntu запущена повторно;
Fedora в Boxes уже установлена на диск и не использует Live-загрузку.
Сведения о текущем запуске и незавершённых проверках — в [RESUME.md](RESUME.md).

Рабочая связка: хост KVM → Ubuntu KVM → Fedora KDE Plasma / Wayland KVM.

## Текущие машины

- На хосте: `lab2-ubuntu`, libvirt `qemu:///session`, 8 ГиБ RAM, 10 vCPU, host-passthrough и SVM.
- В Ubuntu: `fedora-unkno`, пользовательский libvirt `qemu:///session`, 4 ГиБ RAM, 8 vCPU, host-passthrough, 3D выключено.
- В сохранённой проверке Fedora загрузилась до рабочего стола; с клавиатуры закрыто приветствие и открыт Konsole. `loginctl` показал активный KDE-сеанс `Type=wayland`. Это подтверждение прежнего запуска, а не текущее состояние питания.
- QMP Fedora: `enabled=true`, `present=true`. `systemd-detect-virt` внутри Fedora: `kvm`.
- Fedora впоследствии установлена на диск; изменения сохраняются. Подтверждение: `evidence/fedora-installed-runtime.txt`.

## Исправленные блокеры

1. В VirtualBox передача AMD-V была выключена. Она включена, но запуск L2 с KVM воспроизвёл зависание L1 и потерю heartbeat. Эта связка больше не используется для текущей работы.
2. По просьбе пользователя Ubuntu перенесена на KVM в virt-manager. Оба диска скопированы из VDI в qcow2 в `/home/huji/VirtualMachines/lab2-ubuntu/`. Исходные VDI сохранены и больше не изменялись после переноса.
3. Установлены QEMU Guest Agent и SSH-сервер в Ubuntu, добавлен публичный SSH-ключ хоста. Службы Guest Additions VirtualBox отключены в новой копии.
4. При давлении на память в Ubuntu найдены задачи в `kvm_async_pf_task_wait`. После добавления `no-kvmapf` и перезапуска проверены выполнение команд в L1/L2 и работа GUI. Этот параметр добавлен и в командную строку Fedora. Назначение параметра: https://kernel.org/doc/html/latest/admin-guide/kernel-parameters.html
5. Fedora настроена на прямую загрузку ядра и initrd из её Live ISO. Добавлены последовательный журнал и канал QEMU Guest Agent.

## Повторный запуск и диагностика

См. `README.md` и `start-lab.sh`. Пароль в проекте не сохранён.

Доказательства: `evidence/l1-kvm.xml`, `evidence/nested-kvm.txt`, `evidence/fedora-runtime.txt`, `evidence/nested-desktop.png`. Исторический лог зависания VirtualBox: `evidence/vbox-nested-hang.log`.

Память хоста почти полностью используется; swap активен. Большие объёмы RAM для гостей без освобождения памяти хоста ухудшат отзывчивость.

Остальные пункты лабораторной (RDP, Helios, снимки и т. д.) этой проверкой не подтверждались.
