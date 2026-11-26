# Как заработал стек Ubuntu → Fedora с вложенным KVM

Актуализация 24 ноября 2026: Fedora уже установлена на постоянный диск
и загружается без ISO. Разделы 4–5 ниже описывают историческую подготовку
Live-системы. `configure-fedora-kvm.py` к установленной VM не применять.
Текущие машины и оставшиеся проверки перечислены в [RESUME.md](RESUME.md)
и [TODO.md](TODO.md).

## Результат

```text
Физический компьютер: Ryzen 5 5600H, 12 логических CPU, около 15 ГиБ RAM
└── KVM / libvirt / virt-manager на хосте
    └── Ubuntu lab2-ubuntu: 8 ГиБ RAM, 10 vCPU, host-passthrough + SVM
        └── KVM / пользовательский libvirt / GNOME Boxes
            └── Fedora KDE installed: 4 ГиБ RAM, 8 vCPU, Plasma / Wayland
```

Память Fedora выделяется **из памяти Ubuntu**, а не дополнительно к её 8 ГиБ.
Обе машины используют аппаратное ускорение. SPICE передаёт изображение и ввод;
Wayland используется для графических сеансов. Вложенный KVM сам по себе не
зависит от Wayland.

## Что не получалось и что изменили

| Наблюдение | Что сделали | Что удалось подтвердить |
|---|---|---|
| Первоначальная сессия агента не видела `/dev/kvm` и `/dev/vboxdrv`, подключение к Niri возвращало `Operation not permitted`. | Пользователь предоставил доступ к хосту. | Это было ограничение песочницы, а не доказательство отсутствия драйверов на компьютере. |
| В Ubuntu под VirtualBox не передавался SVM: `NestedHWVirt = 0`, гостевой SVM `0 (1)`. | В выключенной VM включили `--nested-hw-virt on`. | В новом логе появились `NestedHWVirt = 1`, SVM `1 (1)`, внутри Ubuntu заработал `kvm-ok`. |
| После включения SVM запуск Fedora с KVM всё равно подвешивал Ubuntu; VirtualBox сообщал о потере heartbeat. | Перенесли Ubuntu на KVM в virt-manager, скопировав оба VDI в отдельные qcow2. | Связка KVM → KVM запускала Fedora, а Ubuntu продолжала отвечать. Точную внутреннюю причину зависания VirtualBox не установили. |
| Изначально Fedora использовала `type='qemu'`, то есть программную эмуляцию. | Поменяли тип домена на `kvm`, CPU на `host-passthrough`. | QMP `query-kvm` вернул `enabled: true` и `present: true`. Сам `kvm-ok` этого ещё не доказывает. |
| Ресурсов для вложенной Plasma было мало. | Увеличили Ubuntu до 8 ГиБ / 10 vCPU, Fedora до 4 ГиБ / 8 vCPU. | Fedora загрузилась до рабочего стола. На хосте активно используется swap; дальнейшее увеличение RAM без освобождения памяти хоста не гарантирует ускорения. |
| При давлении на память отдельные задачи Ubuntu, включая поток QEMU, зависали в `kvm_async_pf_task_wait`. | Добавили `no-kvmapf` в загрузку Ubuntu, затем и Fedora, перезапустили Ubuntu. | После изменения выполнились команды в обоих гостях и заработал интерфейс Fedora. Это проверенный здесь обход проблемы, а не доказательство конкретного бага ядра. |
| Установка гостевого агента через `virt-customize` не проходила: установщик пытался подключиться к `127.0.0.1:12334`. | Прокси из окружения хоста перенаправили на адрес хоста, доступный служебной VM libguestfs: `169.254.2.2:12334`. | Пакеты установились. В конфигурации Ubuntu этот прокси не обнаружился. Специальный адрес относится к этой служебной сети, а не к любой VM. |
| Клавиша, отправленная для выбора загрузки Fedora, попала уже в проверку ISO и прервала её. | Настроили прямую загрузку ядра и initrd с того же ISO, добавили последовательный журнал. | Загрузка стала наблюдаемой и перестала зависеть от выбора пункта GRUB. Это удобство диагностики, не условие работы KVM. |
| После запуска графического сеанса изображение некоторое время оставалось чёрным. | Проверяли журнал и гостевой агент, дождались запуска Plasma. 3D оставили выключенным. | Появился рабочий стол, закрывалось приветствие, открывался Konsole. Отдельное исправление графического драйвера не потребовалось. |

## Как собрать такую конфигурацию

### 1. Подготовить KVM на физическом хосте

Нужны включённый SVM в BIOS/UEFI, QEMU, libvirt, virt-manager и доступ пользователя
к `/dev/kvm`. На этом компьютере всё это уже было установлено.

Для AMD проверить:

```bash
ls -l /dev/kvm
cat /sys/module/kvm_amd/parameters/nested
```

Параметр `nested` должен быть `1` или `Y`. Если он выключен, включить его через
настройку модуля `kvm_amd` и перезагрузить хост. Не перезагружать модуль при
работающих VM.

### 2. Создать Ubuntu в virt-manager

Использовать подключение **QEMU/KVM User session**, то есть `qemu:///session`.
В нашей конфигурации:

- имя `lab2-ubuntu`;
- 8192 МиБ RAM, 10 vCPU;
- CPU `host-passthrough`, передача SVM;
- Q35, SPICE, Virtio video, без 3D;
- обычная пользовательская сеть QEMU;
- канал Virtio с именем `org.qemu.guest_agent.0`.

Минимальный фрагмент XML CPU:

```xml
<cpu mode='host-passthrough' check='none' migratable='off'>
  <feature policy='require' name='svm'/>
</cpu>
```

Можно установить новую Ubuntu. Для переноса существующей Ubuntu сначала
выключить VirtualBox VM, затем конвертировать **каждый** нужный диск:

```bash
qemu-img convert -p -f vdi -O qcow2 /путь/ubuntu.vdi /новый/путь/ubuntu.qcow2
```

В нашей миграции оба диска подключены через SATA, сохранён BIOS-режим загрузки
исходной машины. Для иной исходной VM нужно сохранить её режим BIOS/UEFI.
Исходные VDI остаются самостоятельной копией, синхронизации с qcow2 нет.

### 3. Подготовить Ubuntu как гипервизор L1

Внутри Ubuntu:

```bash
sudo apt install qemu-kvm libvirt-daemon-system libvirt-clients \
  gnome-boxes virt-manager cpu-checker qemu-guest-agent
sudo usermod -aG kvm,libvirt "$USER"
```

После изменения групп выйти и войти снова. Проверить:

```bash
id
kvm-ok
ls -l /dev/kvm
```

Для нашей конфигурации в `/etc/default/grub` к существующему значению
`GRUB_CMDLINE_LINUX_DEFAULT` добавлен `no-kvmapf`. После правки:

```bash
sudo update-grub
sudo reboot
```

После загрузки проверить наличие `no-kvmapf` в `cat /proc/cmdline`.
Параметр отключает паравиртуализованную асинхронную обработку page fault,
но сохраняет аппаратное ускорение KVM.

Для перенесённой Ubuntu также отключены службы VirtualBox Guest Additions.
Для диагностического доступа установлен QEMU Guest Agent. SSH-сервер и
SSH-ключ были добавлены как дополнительный способ доступа; для самого
вложенного KVM они не нужны.

### 4. Создать Fedora в Ubuntu

В GNOME Boxes выбрать Fedora KDE Live ISO. Назначить 4096 МиБ RAM и 8 vCPU,
отключить 3D. В пользовательском libvirt внутри Ubuntu проверить домен:

```bash
virsh -c qemu:///session list --all
virsh -c qemu:///session dumpxml fedora-unkno
```

Тип домена должен быть `kvm`, CPU — `host-passthrough`. Здесь имя машины
`fedora-unkno` появилось при первоначальном создании в Boxes; для новой машины
его нужно заменить на фактическое имя.

### 5. Историческая прямая загрузка Fedora Live

Этот шаг относится к первоначальной Live-конфигурации. Для текущей
установленной Fedora он не нужен: используется загрузка с диска без ISO.

В Ubuntu извлечь файлы из использованного ISO:

```bash
sudo mkdir -p /mnt/fedora-iso
sudo mount -o loop,ro ~/Fedora-KDE-Desktop-Live-44-1.7.x86_64.iso /mnt/fedora-iso
mkdir -p ~/boot/fedora
cp /mnt/fedora-iso/boot/x86_64/loader/{linux,initrd} ~/boot/fedora/
sudo umount /mnt/fedora-iso
```

При выключенной Fedora скопировать `configure-fedora-kvm.py` из этого проекта
в Ubuntu и выполнить его **от vboxuser**, затем:

```bash
python3 configure-fedora-kvm.py
virsh -c qemu:///session start fedora-unkno
```

Скрипт рассчитан на уже существующий домен `fedora-unkno` и конкретный ISO
Fedora 44 с меткой `Fedora-KDE-Live-44`. ISO должен оставаться подключённым:
ядро и initrd не заменяют Live-файловую систему. Для другого ISO пути и метку
нужно брать из его загрузочной конфигурации.

Скрипт задаёт:

```text
root=live:CDLABEL=Fedora-KDE-Live-44 rd.live.image no-kvmapf console=tty0 console=ttyS0,115200n8
```

Журнал сохраняется в Ubuntu: `~/fedora-serial.log`.

### 6. Проверить результат

В Ubuntu:

```bash
virsh -c qemu:///session qemu-monitor-command fedora-unkno \
  '{"execute":"query-kvm"}'
```

Ожидается `enabled: true`, `present: true`.

В терминале самой Fedora:

```bash
systemd-detect-virt
echo "$XDG_SESSION_TYPE"
free -h
nproc
```

Ожидаются `kvm`, `wayland`, около 4 ГиБ RAM и 8 CPU. Проверить, что рабочий
стол реагирует на клавиатуру, открываются приложения, а Ubuntu остаётся
доступной. Наличие `/dev/kvm` и работающий процесс QEMU по отдельности этого
не доказывают.

## Как запускать уже собранный стек на этом компьютере

```bash
./start-lab.sh
```

Скрипт запускает Ubuntu, ждёт её гостевой агент, запускает Fedora и открывает
консоль Ubuntu в virt-manager. После входа в Ubuntu открыть GNOME Boxes и Fedora.

Для диагностических команд через `lab2-guest.py --fedora` дополнительно нужен
канал `org.qemu.guest_agent.0` у Fedora. В нашем Live ISO агент уже установлен;
канал добавлен в конфигурацию Fedora. Это средство диагностики, не обязательное
условие работы Plasma.

Выключать сначала Fedora, затем Ubuntu. Текущая Fedora установлена на диск;
изменения сохраняются. Полнота лабораторной проверяется отдельно по TODO.md.

## Подтверждения и документация

- `evidence/nested-kvm.txt`: QMP и параметры Fedora со стороны Ubuntu.
- `evidence/fedora-runtime.txt`: выполнение команд внутри Fedora, KDE/Wayland.
- `evidence/nested-desktop.png`: Konsole внутри Fedora в Boxes и virt-manager.
- [Вложенный KVM — документация ядра](https://www.kernel.org/doc/html/next/virt/kvm/x86/running-nested-guests.html).
- [`no-kvmapf` — параметры ядра](https://kernel.org/doc/html/latest/admin-guide/kernel-parameters.html).
