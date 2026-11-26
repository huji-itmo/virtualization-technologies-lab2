# Лабораторная работа 2: вложенный KVM

Разбор проблем и пошаговое воспроизведение: [STACK-SETUP.md](STACK-SETUP.md).

Рабочая конфигурация на этом компьютере:

- Хост → Ubuntu `lab2-ubuntu` в virt-manager (`qemu:///session`): KVM, 8 ГиБ RAM, 10 vCPU, host-passthrough + SVM.
- Ubuntu → Fedora `fedora-unkno` в GNOME Boxes (`qemu:///session` внутри Ubuntu): KVM, 4 ГиБ RAM, 8 vCPU, KDE Plasma / Wayland.
- Ubuntu и Fedora используют параметр ядра `no-kvmapf`: при его отсутствии наблюдались задачи, застрявшие в `kvm_async_pf_task_wait`.
- Fedora в Boxes установлена на постоянный диск; загрузка без ISO подтверждена. Её overlay `/mnt/storage/fedora-system.qcow2` зависит от общего base `/mnt/storage/fedora-base.qcow2`.
- Отдельно созданы основная VM `GrigorevDavidVladimirovich-P3415` и её клон в системном libvirt Ubuntu, а также установленная Fedora для прямого запуска QEMU на `/mnt/storage/VM/Fedora-36.img`.

Актуальные выполненные пункты и оставшиеся проверки: [TODO.md](TODO.md).
Контекст продолжения: [RESUME.md](RESUME.md). `report.pdf` пересобран и
визуально проверен 24 ноября 2026. Ограничения физического моста, мониторинга
Boxes и требуемого multicast MAC описаны в отчёте; карта доказательств —
[evidence/INDEX.md](evidence/INDEX.md).

## Запуск

На хосте в нужной графической сессии:

```bash
virsh -c qemu:///session list --all
virsh -c qemu:///session start lab2-ubuntu
virt-manager --connect qemu:///session --show-domain-console lab2-ubuntu
```

Запускайте Ubuntu только если она выключена. Войдите как `vboxuser`;
затем откройте GNOME Boxes и нужную Fedora. `start-lab.sh` автоматически
запускает Boxes Fedora и не подходит для одновременной работы с другой
вложенной VM при ограниченной памяти. Пароль в проекте не хранится.

Новые диски Ubuntu находятся в `/home/huji/VirtualMachines/lab2-ubuntu/`. Исходные VDI VirtualBox сохранены отдельно; это независимые копии, последующие изменения между ними не синхронизируются.

## Проверка

На хосте:

```bash
python3 lab2-guest.py 'kvm-ok'
python3 lab2-guest.py --fedora 'uname -a; systemd-detect-virt; free -h'
```

`lab2-guest.py` выполняет переданную команду от root через гостевой агент; флаг `--fedora` направляет её во вложенную Fedora. Используйте только доверенные команды.

Подтверждения запуска и конфигурации находятся в `evidence/`. В Ubuntu
последовательный журнал Fedora: `/home/vboxuser/fedora-serial.log`.
`configure-fedora-kvm.py` — исторический конфиг Live-загрузки. Не применяйте
его к установленной Fedora: он вернёт загрузку ядра и initrd из Live ISO.

Перед выключением Ubuntu завершайте Fedora. При работающей вложенной Fedora не сохраняйте состояние внешней Ubuntu.
