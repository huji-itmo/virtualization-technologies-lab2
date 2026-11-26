#import "report-style.typ": report
#import "title-page-template.typ": title-page

#show: report

#title-page(
  subject: "Теория виртуализации",
  work-type: "Лабораторная работа",
  work-number: "2",
  student-name: "Григорьев Давид Владимирович",
  student-group: "Р3415",
  reviewer-name: "к.т.н.\nдоцент\nБелозубов Александр Владимирович",
  city: "Санкт-Петербург",
  year: "2026",
)

#pagebreak()
#outline(title: [Содержание])
#pagebreak()

= Цель работы

Изучить работу гипервизоров и средств виртуализации в Unix-системе на примере
GNOME Boxes, QEMU/KVM, Virtual Machine Manager (virt-manager), libvirt и
virt-install. Настроить виртуальные машины, проверить их свойства, управление,
снимки состояния и сетевые параметры.

= Ход работы

== Подготовка гостевой системы

#strong[Шаги 1–2.] Практические действия выполнялись в гостевой ОС Ubuntu. В настройках
виртуальной машины добавлен дополнительный жёсткий диск на 30 ГБ с интерфейсом
SATA. Затем открыты настройки процессора: проверены число назначенных
виртуальных процессоров и доступные флаги виртуализации. Первоначально
использовался VirtualBox; после переноса Ubuntu на KVM ей назначены
8 ГиБ RAM и 10 vCPU с передачей SVM. Результат `kvm-ok`:
`KVM acceleration can be used`.

#figure(image("screenshots/01-host-disk.png", width: 85%), caption: [Дополнительный SATA-диск объёмом 30 ГБ в настройках гостевой Ubuntu])

#figure(image("screenshots/14-ubuntu-tools-and-share.png", width: 95%), caption: [Проверка CPU, аппаратной виртуализации, дисков и общей папки в Ubuntu])


#strong[Шаги 3–4.] Для обмена файлами между основной и гостевой системами создана
общая папка `Soft`, после переноса подключённая через 9p и `/etc/fstab`.
Запись из Ubuntu проверена на хосте. В ней сохранён ISO-образ Fedora KDE 44,
загруженный с `mirror.yandex.ru`. Предпочтение отдавалось Live-образу, который
позволяет запустить ОС без установки на виртуальный диск. Этот образ далее
использовался в GNOME Boxes. SHA-256 совпала с опубликованной CHECKSUM;
результат сохранён в `evidence/fedora-iso-sha256.txt`.

#figure(image("screenshots/14-ubuntu-tools-and-share.png", width: 85%), caption: [Общая папка Soft и загруженный ISO-образ])

== Работа с GNOME Boxes

#strong[Шаги 4.1–4.5.] GNOME Boxes установлен в Ubuntu командой `sudo apt install
gnome-boxes` (в Fedora для установки используется `sudo dnf install
gnome-boxes`). В Boxes создана виртуальная машина Fedora с Live ISO-образом.
В актуальной конфигурации ей выделены 4 ГиБ оперативной памяти и 8 виртуальных процессоров. В свойствах
машины рассмотрены доступные изменения конфигурации и управление её состоянием.

Первоначально Ubuntu работала в VirtualBox, поэтому для Fedora использовалась вложенная
виртуализация. В настройках Ubuntu включена передача VT-x/AMD-V; внутри Ubuntu
обнаружено устройство `/dev/kvm`. Однако при запуске Fedora с KVM Ubuntu
переставала отвечать, в том числе после уменьшения числа процессоров Fedora.
Конфигурация машины libvirt была изменена с `type='kvm'` на `type='qemu'` с
удалением режима CPU `host-passthrough`. После этого команда запуска сообщила,
что машина запущена, а Ubuntu оставалась доступной. Этот вариант использует
программную эмуляцию и может работать медленнее KVM. При последующей попытке
VirtualBox завершился из-за нехватки памяти на физическом компьютере: это
подтверждено сообщением OOM killer в журнале ядра. Объём памяти Ubuntu в
VirtualBox уменьшен с 8 до 5 ГиБ. После повторного запуска Fedora в Boxes
встроенная проверка носителя завершилась результатом `PASS`, затем появился экран
загрузки Fedora. Позднее журнал ядра Ubuntu показал, что процесс QEMU был
завершён из-за нехватки памяти в Ubuntu. В Ubuntu создан и включён файл подкачки
объёмом 2 ГиБ. Видеопамять Ubuntu в VirtualBox увеличена с 16 до 128 МиБ,
а 3D-ускорение виртуальной машины Fedora отключено. После повторного запуска
Fedora загрузилась до рабочего стола KDE в режиме Live. Работоспособность
интерфейса проверена закрытием окна приветствия с клавиатуры.

=== Рабочая конфигурация вложенного KVM

После воспроизведения зависания при запуске вложенного KVM в VirtualBox
Ubuntu перенесена в virt-manager на хосте. Для переноса созданы независимые
копии обоих дисков в формате qcow2; исходные VDI сохранены. Ubuntu назначены
8 ГиБ памяти и 10 vCPU, используется KVM и режим CPU host-passthrough с передачей
SVM. Внутри Ubuntu Fedora запускается через пользовательский libvirt и GNOME
Boxes с KVM, 4 ГиБ памяти и 8 vCPU.

При нагрузке на память в Ubuntu наблюдались задачи, ожидающие в
`kvm_async_pf_task_wait`. В параметры ядра Ubuntu и Fedora добавлен
`no-kvmapf`, отключающий паравиртуализованную асинхронную обработку page fault.
После перезапуска Ubuntu осталась доступной при работе Fedora. Команда
`kvm-ok` в Ubuntu подтвердила возможность ускорения, а запрос QMP `query-kvm`
для Fedora вернул `enabled: true` и `present: true`.

Fedora загружена с ядром и initrd из исходного Live ISO. Проверены рабочий
стол KDE Plasma, закрытие окна приветствия и открытие Konsole с клавиатуры.
Через гостевой агент внутри Fedora выполнены команды: `systemd-detect-virt`
вернула `kvm`, а `loginctl` подтвердил активный сеанс KDE типа `wayland`.
Этот кадр относится к первоначальному Live-запуску. Впоследствии Fedora
установлена на постоянный диск: загрузка без ISO, корневая Btrfs на
`/dev/vda3`, SELinux Enforcing и параметр `no-kvmapf` подтверждены в
`evidence/fedora-installed-runtime.txt`. В Boxes машина называется
`Fedora KDE (installed)`; изменения установленной системы сохраняются.

#figure(image("screenshots/12-nested-kvm.png", width: 95%), caption: [Fedora KDE Plasma во вложенном KVM: GNOME Boxes в Ubuntu, запущенной через virt-manager])

В Boxes 49.1 проверены настройки CPU, RAM, лимита хранилища, устройств,
общих ресурсов и снимков. В работающей машине доступны перезапуск и
принудительное выключение. В представлении списком отображается состояние
«Запущено»; в проверенных окнах этой версии графики CPU, RAM и I/O не обнаружены.
Вкладка «Ресурсы» показывает назначенные лимиты, а не измеренную нагрузку.
Набор этих настроек соответствует
#link("https://help.gnome.org/gnome-boxes/interface.html")[описанию интерфейса GNOME Boxes].

#figure(image("screenshots/05-boxes-live.png", width: 85%), caption: [Рабочий стол Fedora Live в GNOME Boxes])

#figure(image("screenshots/41-boxes-resources.png", width: 95%), caption: [Ресурсы VM в GNOME Boxes: 8 vCPU, 4 ГиБ памяти, разрешён запуск в фоне])

На данном экране Boxes отображает предел хранилища 10 ГиБ и использование
213 КБ. После перехода на диск с базовым образом эти значения интерфейса
не следует считать фактическим объёмом всей цепочки qcow2; данные дисков
проверяются отдельно средствами libvirt и qemu-img.

Для оперативного наблюдения за этой же машиной использован libvirt
пользователя `vboxuser`: `virsh -c qemu:///session domstats fedora-unkno
--cpu-total --balloon --block --interface`. Две выборки с интервалом
несколько секунд сохранены в `evidence/boxes-monitoring-runtime.txt`.
`cpu.time` — накопленное процессорное время в наносекундах, а не процент
нагрузки; `balloon.current` — выделенная память в КиБ, `balloon.unused` —
неиспользуемая память по данным гостя. Для диска доступны счётчики прочитанных
и записанных байтов. У этой Boxes VM сеть задана дополнительными аргументами
QEMU, поэтому libvirt вернул `net.count=0`: сетевую статистику этой командой
получить не удалось. Этот способ мониторинга является альтернативой,
а не встроенными графиками Boxes.

#figure(image("screenshots/48-boxes-running-list.png", width: 85%), caption: [Состояние запущенной Fedora в списке GNOME Boxes 49.1])

#figure(image("screenshots/49-boxes-libvirt-monitoring.png", width: 100%), caption: [Оперативные показатели машины Boxes через её пользовательский libvirt: CPU и память])

#strong[Шаги 4.6–4.8.] В установленной версии GNOME Boxes 49.1 удалённые
подключения больше не поддерживаются. Поэтому соединение с Helios проверено
через SSH из гостевой Ubuntu с учётной записью `s389491` на порту 2222.
Прямое соединение закрывалось; через HTTP CONNECT-прокси на хосте соединение
установилось. Сервер вернул имя `helios.cs.ifmo.ru` и тип ОС `FreeBSD`.
Приватный SSH-ключ в Ubuntu не копировался: использована передача SSH-агента
с хоста. Подтверждение сохранено в `evidence/helios-from-ubuntu.txt`.

Внешняя Ubuntu использует пользовательскую сеть QEMU и адрес `10.0.2.15`.
Внутри Ubuntu сеть libvirt `default` задаёт мост `virbr0`, адрес
`192.168.122.1/24`, DHCP и `forward mode='nat'`. NIC основной Fedora
подключён к `virbr0`. Таким образом, режим `bridge=virbr0` в команде
virt-install обеспечивает соединение с виртуальным NAT-мостом внутри Ubuntu.
Выход хоста в сеть осуществляется через Wi-Fi-интерфейс `wlan0` в режиме
клиента (`managed`). Документация libvirt указывает, что обычный Linux-мост
не поддерживает подключение беспроводного клиентского интерфейса
(#link("https://wiki.libvirt.org/Networking.html")[libvirt: Networking]).
Мост с физической LAN не настроен и не проверен;
пункт 4.8 методички в исходном виде не выполнен. Рабочая альтернатива стенда —
NAT и проброс TCP-портов для SSH/RDP. Повторная проверка конфигурации:
`evidence/network-recheck-2026-11-24.txt`.

#figure(image("screenshots/06-helios.png", width: 90%), caption: [Проверка SSH-подключения к Helios из гостевой Ubuntu])

#strong[Шаги 4.9–4.11.] Затем было проверено подключение к удалённому рабочему столу Windows по RDP.
На физическом хосте создана отдельная VM `lab2-win10` с Windows 10 Pro 22H2,
4 ГиБ RAM, 4 vCPU и диском 40 ГиБ. В ней включены RDP, NLA и правило
межсетевого экрана. Из Ubuntu выполнен вход через FreeRDP по адресу
`10.0.2.2:13389` с учётной записью `LAB2-WIN10\vboxuser`.
Проброс порта направляет соединение в Windows на TCP 3389.
Активный сеанс `rdp-tcp` подтверждён в `evidence/rdp-live-session.txt`.
Это подключение к собственной VM на хосте, а не к компьютеру напарника.

#figure(image("screenshots/07-rdp.png", width: 95%), caption: [Подключение из Ubuntu к Windows 10 Pro по RDP])

== Работа с QEMU и KVM

#strong[Шаги 5–10.] В Ubuntu установлены QEMU и необходимые компоненты. Поддержка KVM проверена
системной утилитой `kvm-ok`; получен результат `KVM acceleration can be used`. В каталоге `VM` создан образ
диска `Fedora-36.img` формата qcow2 размером 10 ГБ. После этого QEMU был
запущен сначала для проверки запуска, а затем с ISO-образом Fedora для
установки гостевой ОС.

```bash
mkdir -p /mnt/storage/VM
qemu-img create -f qcow2 /mnt/storage/VM/Fedora-36.img 10G
```

#strong[Шаг 11.] Для установленной гостевой системы подготовлена команда запуска в
полноэкранном режиме с MAC-адресом `17:10:20:22:20:09`. Для этого к команде
`qemu-system-x86_64` добавляются параметры `-full-screen` и сетевой интерфейс
с заданным MAC-адресом, например `-netdev user,id=n1 -device
virtio-net-pci,netdev=n1,mac=17:10:20:22:20:09`.

Принятие указанного MAC самим QEMU подтверждено запросом QMP
`query-rx-filter` в `evidence/qemu-direct-demo.txt`; `query-kvm` вернул
`enabled: true` и `present: true`. У первого октета `0x17` младший бит
равен единице: это групповой (multicast) адрес. Его принятие эмулятором
не подтверждает работоспособность сети гостевой Linux с таким адресом.
Первый запуск установленной Fedora выполнен с автоматически назначенным MAC.

После установки выполнена отдельная проверка в Fedora:
`sudo ip link set dev ens3 address 17:10:20:22:20:09`.
Linux вернул `RTNETLINK answers: Cannot assign requested address`;
интерфейс остался UP с исходным MAC `52:54:00:12:34:56`.
Следовательно, требуемый адрес можно передать QEMU, но использовать его
как обычный адрес интерфейса Linux в проверенной конфигурации нельзя.

#figure(image("screenshots/47-qemu-multicast-mac-rejected.png", width: 100%), caption: [Сохранённый параметр no-kvmapf и отказ Linux назначить multicast MAC сетевому интерфейсу])

#figure(image("screenshots/36-qemu-fedora-live.png", width: 100%), caption: [Прямой запуск установочного Live-образа Fedora KDE через QEMU с ускорением KVM])

В прямом запуске QEMU выполнена установка Fedora KDE 44 на отдельный
qcow2-диск ёмкостью 10 ГиБ. Установщик завершился сообщением
`Successfully installed`. Затем QEMU запущен без параметра `-cdrom`,
с загрузкой `-boot c`. Установленная Fedora открыла первоначальную
настройку Plasma, что подтверждает загрузку с диска без ISO.

#figure(image("screenshots/42-qemu-install-success.png", width: 95%), caption: [Успешное завершение установки Fedora KDE 44 в отдельной VM QEMU])

#figure(image("screenshots/43-qemu-disk-first-boot.png", width: 100%), caption: [Первый запуск установленной Fedora с qcow2-диска без ISO])

Первоначальная настройка Plasma завершена, создан пользователь `vboxuser`
с правами wheel и выбран часовой пояс Europe/Moscow. После входа проверены
Fedora 44, загрузка с `/dev/sda3` (Btrfs), `systemd-detect-virt: kvm`
и активный интерфейс `ens3`. Для этого запуска в GRUB добавлен `no-kvmapf`,
затем параметр сохранён через `grubby --update-kernel=ALL --args=no-kvmapf`.
Наблюдение само по себе не устанавливает причину прежней задержки интерфейса.
USB tablet добавлен параметрами `-device qemu-xhci -device usb-tablet`;
выборы мастера проверены мышью. Запуск с `-full-screen` занимает экран Ubuntu.

```bash
sudo qemu-system-x86_64 \
  -enable-kvm -cpu host -smp 4 -m 4096 \
  -drive file=/mnt/storage/VM/Fedora-36.img,format=qcow2 \
  -boot c -vga virtio -display gtk -full-screen \
  -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci
```

#figure(image("screenshots/44-qemu-setup-complete.png", width: 90%), caption: [Первоначальная настройка установленной Fedora завершена])

#figure(image("screenshots/46-qemu-fullscreen.png", width: 100%), caption: [Полноэкранное окно QEMU в Ubuntu: рабочий стол Fedora и проверка установленной ОС, KVM и сетевого интерфейса])

== Работа с Virtual Machine Manager и libvirt

#strong[Шаги 12–22.] Для управления виртуальными машинами установлены QEMU/KVM, libvirt и
`virt-manager`. Пользователь добавлен в группу `libvirt`, служба libvirt
проверена, после чего гостевая система перезапущена. Корректность настройки
виртуализации проверена повторно. В Virtual Machine Manager создана виртуальная
машина с именем `FIO-Р3415`, проверены её системные параметры и добавлен
дополнительный диск объёмом 10 МиБ.

#figure(image("screenshots/27-fedora-cpu.png", width: 90%), caption: [Процессоры Fedora: 8 vCPU и передача конфигурации CPU хоста (host-passthrough); Ubuntu предоставляет 10 логических процессоров])

#figure(image("screenshots/28-fedora-memory.png", width: 90%), caption: [Память Fedora: текущее и максимальное выделение — 4096 МиБ])

С помощью интерфейса Virtual Machine Manager изучены доступные параметры
виртуальной машины и средства наблюдения за ней во время работы: состояние,
нагрузка процессора, использование памяти и активность устройств (набор
показателей зависит от конфигурации и версии интерфейса).

#strong[Шаги 23–27.] Для машины `FIO-Р3415` создан исходный снимок
`before-browser`. В Fedora KDE (installed), открытой через GNOME Boxes,
установлен и запущен Yandex Browser. Браузер также установлен и запущен
в машине, переименованной в `GrigorevDavidVladimirovich-P3415`.
После восстановления снимка `before-browser` машина загружена повторно.
Команда `rpm -q yandex-browser-stable` вывела
`package yandex-browser-stable is not installed`, что подтверждает отмену
установки браузера.

#figure(image("screenshots/21-yandex-virt-manager.png", width: 100%), caption: [Яндекс Браузер в Fedora VM GrigorevDavidVladimirovich-P3415; справа — состояние машины и график использования ЦП в virt-manager])

#figure(image("screenshots/19-before-browser-snapshot.png", width: 90%), caption: [Исходный снимок before-browser])

#figure(image("screenshots/22-yandex-after-rollback.png", width: 100%), caption: [Проверка после восстановления снимка: пакет Яндекс Браузера не установлен])

Проверенная сеть основной Fedora — `default` с NAT через `virbr0`.
Изолированная сеть libvirt без `forward` позволяет обмен между VM и хостом
этой сети без маршрутизации наружу; мост с физическим интерфейсом позволяет
подключить VM к LAN при поддержке со стороны интерфейса и сети.
Эти альтернативные режимы в данном стенде не испытывались.

#figure(image("screenshots/26-extra-disk-10MiB.png", width: 100%), caption: [Дополнительный VirtIO-диск размером 10 МиБ в конфигурации виртуальной машины])

Для управления доменом использовались команды `virsh`: просмотр списка
виртуальных машин, запуск и штатное выключение. Также изучены команды
перезагрузки, остановки, принудительного выключения и добавления машины в
автозапуск. Через мастер virt-manager создан клон
`GrigorevDavidVladimirovich-P3415-clone` с копированием обоих дисков.
После запуска клона проверена загрузка рабочего стола Fedora KDE.

#figure(image("screenshots/24-clone-created.png", width: 90%), caption: [Исходная машина и созданный клон в virt-manager])

#figure(image("screenshots/25-clone-running.png", width: 100%), caption: [Рабочий стол Fedora KDE в запущенном клоне])

```bash
virsh list --all
virsh start "$VM_NAME"
virsh shutdown "$VM_NAME"
virsh reboot "$VM_NAME"
virsh autostart "$VM_NAME"
virt-clone --help
```

#figure(image("screenshots/29-virsh-list.png", width: 90%), caption: [Список исходной VM и клона через virsh в Ubuntu])

#figure(image("screenshots/30-virsh-start-autostart.png", width: 85%), caption: [Запуск VM через virsh и включение и отключение автозапуска])

#figure(image("screenshots/32-virsh-shutdown-result.png", width: 85%), caption: [Команды перезагрузки и штатного выключения; итоговый список подтверждает выключенное состояние VM])

#figure(image("screenshots/34-virsh-destroy-result.png", width: 90%), caption: [Принудительное выключение командой virsh destroy; обе VM сохранены в списке и выключены])

Команда `destroy` принудительно выключает работающий домен, сохраняя его
конфигурацию и диски. В данной версии virsh команда `stop` из методички
отсутствует: для штатного выключения используется `shutdown`, для
принудительного — `destroy`.

== Работа с virt-install

#strong[Шаги 29–32.] Установлены `virt-install` и `libosinfo-bin`. Список поддерживаемых систем
получен командой `osinfo-query os`; отдельно отфильтрованы и сохранены записи
для Windows и Fedora. Затем с помощью `virt-install` создана виртуальная
машина с параметрами, заданными в команде.

#strong[Шаги 33–34.] Машина `FIO-Р3415` создана импортом установленного
диска Fedora. Фактически выполненная команда:

```bash
virt-install --connect qemu:///system \
  --name 'FIO-Р3415' --memory 4096 --vcpus 8 \
  --cpu host-passthrough --machine q35 --boot hd --import \
  --osinfo fedora-unknown \
  --disk path=/mnt/storage/fio-r3415.qcow2,format=qcow2,bus=virtio \
  --disk path=/mnt/storage/fio-extra-10MiB.qcow2,format=qcow2,bus=virtio \
  --network bridge=virbr0,model=virtio \
  --graphics spice,listen=none --video virtio \
  --channel unix,target.type=virtio,target.name=org.qemu.guest_agent.0 \
  --noautoconsole
```

`--connect` выбирает системный libvirt внутри Ubuntu, `--name` задаёт имя.
`--memory 4096` и `--vcpus 8` назначают 4096 МиБ RAM и восемь vCPU,
`--cpu host-passthrough` передаёт возможности CPU. `--machine q35`
выбирает чипсет; `--boot hd --import` запускает установленную ОС с диска
без установочного ISO. Из-за отсутствия профиля Fedora 44 использован
`--osinfo fedora-unknown`. Два `--disk` подключают qcow2-диски через VirtIO,
второй имеет ёмкость 10 МиБ. `--network bridge=virbr0,model=virtio`
подключает NIC к виртуальному мосту Ubuntu с NAT. `--graphics` и `--video`
задают SPICE без сетевого слушателя и VirtIO-видео; `--channel` добавляет
канал гостевого агента. `--noautoconsole` запускает VM без открытия консоли.
Исходная команда сохранена в `evidence/create-fio-command.txt`.

#strong[Шаги 35–37.] Виртуальная машина была запущена и проверена. Для фоновой работы используется
управление через libvirt, например запуск домена командой `virsh start`.
Для подключения к машине по SSH необходимы настроенная сеть, доступный из
клиента адрес гостевой ОС, установленный и запущенный SSH-сервер в гостевой
системе, а также разрешённый входящий порт 22.

После холодного запуска основной VM адрес повторно определён через
`virsh -c qemu:///system net-dhcp-leases default`: `192.168.122.33`.
Из Ubuntu выполнена команда `ssh vboxuser@192.168.122.33`; вход по ключу
успешен, `hostname` вернула `fedora-lab2`, `id` — пользователя `vboxuser`
в группе wheel. Службы `sshd` и `qemu-guest-agent` активны.
Лог проверки: `evidence/fio-ssh-from-ubuntu.txt`.

#figure(image("screenshots/50-ssh-ubuntu-to-fedora.png", width: 100%), caption: [SSH-подключение из Ubuntu к основной Fedora VM и проверка пользователя, KVM и служб])

#figure(image("screenshots/39-osinfo-windows.png", width: 90%), caption: [Версия virt-install 5.1.0 и список профилей Windows из osinfo])

#figure(image("screenshots/40-osinfo-fedora.png", width: 90%), caption: [Фрагмент списка профилей Fedora из osinfo; полный вывод сохранён в evidence/os-fedora.txt])

= Контрольные вопросы

== Понятие гипервизора. Типы гипервизоров. Место KVM

Гипервизор управляет виртуальными машинами и распределяет между ними ресурсы
физического компьютера. Гипервизоры первого типа работают непосредственно на
оборудовании, второго типа — поверх основной операционной системы. KVM обычно
относят к первому типу: ядро Linux выполняет роль гипервизора. KVM является
модулем ядра Linux, который предоставляет аппаратную виртуализацию; в типичной
связке QEMU обеспечивает модель устройств и запуск виртуальной машины, а KVM
ускоряет выполнение кода гостевой системы.

== Полная виртуализация и паравиртуализация

При полной виртуализации гостевая ОС работает без изменений и видит виртуальное
оборудование. При паравиртуализации гостевая система взаимодействует с
гипервизором через специально предусмотренные интерфейсы. Бинарная трансляция
заменяет чувствительные инструкции безопасными последовательностями.
Hypercalls позволяют гостевой системе запрашивать услуги гипервизора.
Virtio — набор паравиртуализованных интерфейсов устройств, уменьшающих накладные
расходы на ввод-вывод.

== Аппаратная виртуализация Intel VT-x и AMD-V

VT-x и AMD-V добавляют процессору режимы выполнения гостевого кода. В Intel
режимы VMX root и VMX non-root разделяют исполнение гипервизора и гостя.
Структура VMCS хранит состояние и параметры перехода между ними. VM entry
передаёт управление гостю, а VM exit возвращает его гипервизору при событии,
требующем обработки. EPT/NPT ускоряют преобразование адресов памяти гостя;
IOMMU изолирует и отображает DMA-доступ устройств.

== Архитектура и взаимодействие KVM и QEMU

Модуль KVM ядра предоставляет интерфейс `/dev/kvm` и набор операций `ioctl`.
QEMU создаёт виртуальное оборудование и память, передаёт выполнение виртуального
процессора KVM через цикл `KVM_RUN`. Часть VM exit обрабатывается в KVM;
при необходимости QEMU получает возврат из `KVM_RUN` и обрабатывает событие,
например обращение к эмулируемому устройству. Virtio задаёт эффективный обмен
между гостем и устройством; vhost-net переносит обработку сетевых очередей
в ядро, а vhost-user допускает отдельный backend в пространстве пользователя.
Интерфейс описан в #link("https://www.kernel.org/doc/html/v6.19/virt/kvm/api.html")[документации KVM API].

== Эмуляция и виртуализация. Критерии Попека — Голдберга

Эмуляция воспроизводит поведение другой аппаратной платформы программно;
виртуализация исполняет код гостя на совместимом процессоре с контролем
гипервизора. Требования Попека — Голдберга: эквивалентность поведения гостя
реальной машине, контроль гипервизора над ресурсами и непосредственное
исполнение большей части инструкций. Достаточное условие для классической
виртуализации через trap-and-emulate:
чувствительные инструкции входят в множество привилегированных и могут
перехватываться. В ранних x86 это условие выполнялось
не для всех чувствительных инструкций, поэтому применялись бинарная трансляция,
паравиртуализация и позднее аппаратная поддержка.

== Вложенная виртуализация

При вложенной виртуализации гипервизор L0 запускает систему L1, которая сама
создаёт систему L2. L1 должен видеть виртуализованные возможности CPU и
управлять виртуальными структурами: VMCS относится к Intel VMX,
VMCB — к AMD SVM. L0 согласует состояние виртуализации L1 с аппаратным;
shadow VMCS на Intel уменьшает стоимость части обращений L1 к VMCS.
На нашем AMD-хосте передаётся SVM; дополнительно включена вложенная
виртуализация в модуле `kvm_amd`. Вложенная
виртуализация упрощает тестирование гипервизоров, но добавляет накладные расходы
на обработку переходов и преобразование памяти.

== Форматы виртуальных дисков

Raw хранит данные без сложной структуры и имеет низкие накладные расходы.
QCOW2 поддерживает разреженное выделение, снимки и backing files. VDI, VMDK и
VHDX применяются соответствующими платформами виртуализации. При толстом
выделении место резервируется заранее; тонкое выделение растёт по мере записи.
Механизм copy-on-write сохраняет исходный слой и записывает изменения в
отдельный слой. Утилита `qemu-img` создаёт, проверяет и преобразует образы.

== Библиотека libvirt и virsh

Libvirt предоставляет единый API для управления гипервизорами и ресурсами.
Служба libvirt и её драйверы взаимодействуют с QEMU/KVM и другими платформами.
Виртуальная машина представлена доменом с XML-описанием CPU, памяти, дисков,
сетевых интерфейсов и устройств. Libvirt также управляет виртуальными сетями и
пулами хранения; `virsh` — консольный клиент для этих операций.

== Снимки состояния, резервные копии и клонирование

Снимок фиксирует состояние дисков и, при соответствующем режиме, RAM машины,
позволяя вернуться к нему позднее. Наш `before-browser` создан при
выключенной VM и не содержит снимка оперативной памяти.
Внутренний снимок хранит состояние вместе с образом; внешний использует
отдельные слои дисков. Полная резервная копия независима от исходных файлов,
тогда как связанный клон зависит от базового образа. Для согласованности данных
учитывают состояние гостевой ОС и приложений; QEMU Guest Agent помогает
координировать операции с гостем.

= Вывод

В ходе работы были освоены GNOME Boxes, QEMU/KVM, Virtual Machine Manager,
libvirt и virt-install. Были созданы и настроены виртуальные машины, проверены
способы управления через графический интерфейс и командную строку, а также
изучены диски, сетевые параметры, снимки и средства мониторинга.
Отклонения от методички отражены в ходе работы: удалённый SSH заменён
подключением из терминала Ubuntu, RDP проверен на собственной Windows VM,
физический мост заменён NAT, а показатели Boxes получены через libvirt.
MAC из задания принят QEMU, но отвергнут сетевым интерфейсом Linux.

#pagebreak()
= Дополнительное задание: клон с другим machine type

== Полный текст задания

#quote(block: true)[
Создайте клон с другим machine type. После `virt-clone` измените
`<os><type machine='q35'>`. Проверьте загрузку гостя и объясните, почему
смена chipset может «сломать» уже установленную ОС.
]

== Подготовка исходной ВМ и клонирование

Основная VM лабораторной уже использует Q35. Простая замена её machine type
на `q35` не продемонстрировала бы смену чипсета. Поэтому для дополнительного
задания подготовлена отдельная исходная машина `lab2-chipset-i440fx`:
Fedora 44, KVM, 2 vCPU, 2048 МиБ RAM, BIOS и системный диск VirtIO.
Её установленная ОС взята из существующего неизменяемого образа Fedora;
для исходной VM создан отдельный записываемый overlay.

В Ubuntu выполнены команды:

```bash
sudo qemu-img create -f qcow2 -F qcow2 \
  -b /mnt/storage/fedora-base.qcow2 \
  /mnt/storage/lab2-chipset-i440fx.qcow2
sudo chown --reference=/mnt/storage/fio-r3415.qcow2 \
  /mnt/storage/lab2-chipset-i440fx.qcow2
sudo virt-install --connect qemu:///system \
  --name lab2-chipset-i440fx --virt-type kvm --machine pc \
  --memory 2048 --vcpus 2 --cpu host-passthrough \
  --import --boot hd --osinfo fedora-unknown \
  --disk path=/mnt/storage/lab2-chipset-i440fx.qcow2,\
format=qcow2,bus=virtio \
  --network network=default,model=virtio \
  --graphics none --video none --controller usb,model=none \
  --console pty,target_type=serial \
  --channel unix,target.type=virtio,\
target.name=org.qemu.guest_agent.0 --noautoconsole
```

Профиль `pc` разрешился в `pc-i440fx-10.2`. Исходная Fedora успешно
загрузилась: DMI сообщил `Standard PC (i440FX + PIIX, 1996)`, корневая
Btrfs смонтирована с `/dev/vda3`, `systemd-detect-virt` вернул `kvm`.
В госте создан контрольный файл `/var/tmp/chipset-proof.txt` с текстом
`Fedora chipset clone: source i440fx, target q35` и переводом строки в конце.
После `sync` зафиксирована SHA-256 файла.

Исходная VM штатно выключена через гостевой агент. После проверки состояния
`shut off` выполнено клонирование:

```bash
sudo virsh -c qemu:///system shutdown \
  lab2-chipset-i440fx --mode agent
sudo virt-clone --connect qemu:///system \
  --original lab2-chipset-i440fx --name lab2-chipset-q35 \
  --file /mnt/storage/lab2-chipset-q35.qcow2 \
  --check disk_size=off
```

Проверка размера отключена только для этого разреженного qcow2:
виртуальная ёмкость — 20 ГиБ, фактически занято около 5,4 ГиБ, перед
клонированием доступно 9,3 ГиБ. После копирования осталось около 3,9 ГиБ.
Это не резервирует место для дальнейшего роста образа. Команда
`qemu-img info --backing-chain` подтвердила, что диск клона самостоятельный,
без backing file. Исходный overlay продолжает зависеть от общего base.

У клона появились отдельный диск, новый UUID и MAC
`52:54:00:03:b3:df`; MAC исходной VM — `52:54:00:bc:bb:fb`.
Сразу после `virt-clone` клон ещё имел `pc-i440fx-10.2`:
само клонирование чипсет не меняет.

== Изменение XML клона: i440FX → Q35

XML выключенного клона сохранён через `virsh dumpxml`. Сначала проверено
изменение только атрибута machine на `q35`. Libvirt отказался принять
такое описание: контроллер PCI с индексом 0 должен иметь модель
`pcie-root`, но в старом XML оставался `pci-root`.
Это ошибка совместимости XML ещё до загрузки гостевой ОС.

Для корректного перехода изменены machine type и корневой PCI-контроллер:

```xml
<os>
  <type arch='x86_64' machine='q35'>hvm</type>
  <boot dev='hd'/>
</os>
<controller type='pci' index='0' model='pcie-root'/>
```

Также удалены явно заданные PCI-адреса устройств из старой конфигурации,
чтобы libvirt назначил их для новой топологии. Параметры CPU, RAM, диск
VirtIO, сетевой адаптер VirtIO и BIOS-загрузка сохранены.
Изменения применены только к выключенному клону:

#block(breakable: false)[
```bash
sudo virsh -c qemu:///system dumpxml \
  lab2-chipset-q35 --inactive > chipset-clone-before.xml
sudo virsh -c qemu:///system define \
  /tmp/chipset-q35-requested.xml --validate
sudo virsh -c qemu:///system start lab2-chipset-q35
sudo virsh -c qemu:///system dumpxml \
  lab2-chipset-q35 --inactive > chipset-clone-after.xml
```
]

Файл `chipset-q35-requested.xml` содержит исправленное описание.
После `define` libvirt разрешил псевдоним `q35` в `pc-q35-10.2`,
добавил шесть `pcie-root-port`, SATA-контроллер ICH9 и новые PCI-адреса.
Например, диск VirtIO переместился с `00:04.0` на `03:00.0`,
сетевой адаптер — с `00:02.0` на `01:00.0`.

#figure(image("screenshots/53-chipset-xml-comparison.png", width: 100%), caption: [Сравнение machine type и PCI-контроллеров; сохранённая ошибка при изменении только machine без замены pci-root])

== Проверка загрузки клона

После запуска Q35-клон получил адрес `192.168.122.110`. Из Ubuntu
выполнен вход по SSH, проверены установленная ОС, DMI, PCI-устройства,
корневая файловая система и контрольный файл:

#block(breakable: false)[
```bash
ssh vboxuser@192.168.122.110
cat /etc/fedora-release
cat /sys/class/dmi/id/product_name
systemd-detect-virt
findmnt /
lspci -nn
sha256sum /var/tmp/chipset-proof.txt
systemctl is-active sshd qemu-guest-agent
```
]

Гость сообщил `Fedora release 44` и `Standard PC (Q35 + ICH9, 2009)`.
В `lspci` обнаружены Q35 Host bridge `8086:29c0`, ICH9 LPC
`8086:2918` и SATA AHCI `8086:2922`. В исходной i440FX VM были
Host bridge `8086:1237` и PIIX `8086:7000` / `8086:7010`.
Корневая Btrfs снова смонтирована с `/dev/vda3` в режиме `rw`,
PID 1 — `systemd`, службы SSH и QEMU Guest Agent активны.
Контрольный файл сохранился; SHA-256 до клонирования и после смены чипсета
совпала, проверка `sha256sum -c` дала `OK`:

#text(size: 10pt)[`44f294f5544f72ba9ad6c7820eba00d1fd5606402fd1c462e4c974759febdf3e`].

#figure(image("screenshots/54-chipset-q35-guest-boot.png", width: 100%), caption: [SSH в загруженный Q35-клон: Fedora 44, DMI Q35 + ICH9, корневая Btrfs, PCI-устройства и сохранённый файл])

== Почему смена чипсета может нарушить загрузку

Machine type определяет виртуальную платформу, а не только её название.
Переход i440FX/PIIX → Q35/ICH9 меняет PCI/PCIe-топологию, встроенные
контроллеры и адреса устройств. Различия в корневых контроллерах и
автоматическом назначении адресов описаны в
#link("https://libvirt.org/pci-hotplug.html")[документации libvirt];
семейства machine type — в
#link("https://ubuntu.com/server/docs/explanation/virtualisation/qemu-machine-types/")[документации Ubuntu].

Установленная ОС может не иметь нужного драйвера контроллера хранения
в initramfs или загрузочном окружении. Тогда загрузчик либо ядро не найдут
системный диск. Привязки к именам вроде `/dev/sda` и старым PCI-путям
также могут стать неверными. Для Windows смена контроллера может приводить
к ошибке недоступного загрузочного устройства.

После перенумерации PCI могут измениться имена сетевых интерфейсов:
статическая настройка или правила, привязанные к старому имени/MAC,
потребуют проверки. Дополнительно меняется представляемое гостю
оборудование: ACPI, прерывания и аппаратные идентификаторы, что важно
для некоторых драйверов и систем лицензирования.

Q35 сам по себе не означает UEFI. В данном опыте BIOS сохранён;
одновременная замена BIOS на UEFI потребовала бы отдельно проверить
совместимость загрузчика, наличие EFI System Partition и NVRAM.

В нашей Fedora переход прошёл успешно после исправления XML:
системный диск остался VirtIO, загрузочная запись использует UUID,
а нужные драйверы доступны. Это проверенный результат для данного гостя,
а не гарантия для любой установленной ОС. Перед подобным изменением
следует выключить VM и сохранить исходные XML и диск. При неудаче
можно вернуть старую платформу или загрузиться с rescue-образа
для восстановления драйверов и загрузчика.

Фактические подтверждения: `evidence/chipset-virt-clone.txt`,
`evidence/chipset-source-i440fx.xml`,
`evidence/chipset-clone-before.xml`,
`evidence/chipset-clone-after.xml`,
`evidence/chipset-only-machine-result.txt`,
`evidence/chipset-i440fx-boot.txt` и `evidence/chipset-q35-boot.txt`.
