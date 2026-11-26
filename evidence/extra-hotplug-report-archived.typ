= Дополнительное задание: горячее подключение диска

== Полный текст задания

#quote(block: true)[
Добавьте к работающей ВМ пустой qcow2-диск через
`virsh attach-disk ... --live --config`. Внутри гостя проверьте `/dev/vdb`,
создайте ФС, смонтируйте. Убедитесь, что после перезагрузки диск остался подключён.
]

== Подготовка и подключение

Дополнительное задание выполняется на основной Fedora VM
`GrigorevDavidVladimirovich-P3415` в системном libvirt внутри Ubuntu.
Системный диск уже занимает `vda`, а созданный в основной работе диск
10 МиБ — `vdb`. Поэтому новый диск подключается как `vdc`; существующие
диски не форматируются и не заменяются. Новый образ имеет ёмкость 512 МиБ,
формат qcow2 и серийный номер `LAB2HOTPLUG`, позволяющий однозначно
определить его внутри гостя.

В Ubuntu выполнены команды:

```bash
sudo qemu-img create -f qcow2 \
  /mnt/storage/lab2-hotplug-512MiB.qcow2 512M
sudo chown --reference=/mnt/storage/fio-extra-10MiB.qcow2 \
  /mnt/storage/lab2-hotplug-512MiB.qcow2
sudo virsh -c qemu:///system attach-disk \
  GrigorevDavidVladimirovich-P3415 \
  /mnt/storage/lab2-hotplug-512MiB.qcow2 vdc \
  --targetbus virtio --driver qemu --subdriver qcow2 \
  --serial LAB2HOTPLUG --live --config
```

Параметр `--live` добавляет устройство к работающему домену, а `--config`
сохраняет его в постоянном XML для последующих запусков. Команда `chown`
назначает образу те же владельца и группу, что у уже доступного libvirt
диска. После подключения обе команды `domblklist` — для работающей VM и
с `--inactive` для постоянной конфигурации — показали новый `vdc`.

== Создание файловой системы и проверка данных

Внутри Fedora перед форматированием проверены серийный номер `LAB2HOTPLUG`,
размер 536870912 байт и отсутствие файловой системы на новом диске.
`lsblk` обнаружила `vdc` ёмкостью 512 МиБ. Идентификатор загрузки
`/proc/sys/kernel/random/boot_id` до и после подключения совпал:
`5de6908f-c3a6-4af5-bcef-3f64e362eeea`. Следовательно, диск появился
в рамках того же запуска гостя, без перезагрузки.

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS,SERIAL
sudo mkfs.ext4 -L LAB2_HOTPLUG /dev/vdc
sudo mkdir -p /mnt/lab2-hotplug
sudo mount /dev/disk/by-id/virtio-LAB2HOTPLUG /mnt/lab2-hotplug
printf '%s\n' \
  'lab2 hotplug: attached live and persisted across reboot' \
  | sudo tee /mnt/lab2-hotplug/proof.txt
sync
sha256sum /mnt/lab2-hotplug/proof.txt
```

В смонтированной файловой системе создан файл `proof.txt` с содержимым
`lab2 hotplug: attached live and persisted across reboot` и переводом строки
в конце. После `sync` сохранена его SHA-256:

#text(size: 10pt)[`519f20478d4356f955ee1eb2e1427cd972de00186ff4be14c961d29783bcf1a7`].

`findmnt` подтвердил монтирование `/dev/vdc` в `/mnt/lab2-hotplug`
с типом ext4 и режимом `rw`. UUID файловой системы:
`ee3ebf03-a560-4945-bece-3dc05a9c3427`.

#figure(image("screenshots/51-extra-hotplug-before-reboot.png", width: 100%), caption: [Новый диск vdc в постоянной конфигурации и работающей Fedora: ext4, точка монтирования, тестовый файл и его SHA-256])

== Проверка после полного перезапуска

Для проверки постоянной конфигурации выполнена не только перезагрузка
ОС внутри существующего процесса QEMU, но и штатное выключение домена
с последующим новым запуском. Перед `start` проверен переход домена
в состояние `shut off`:

```bash
sudo virsh -c qemu:///system shutdown \
  GrigorevDavidVladimirovich-P3415 --mode agent
sudo virsh -c qemu:///system start \
  GrigorevDavidVladimirovich-P3415
```

При новом запуске libvirt прочитал сохранённый XML. Диск `vdc` снова
появился в `domblklist` и `lsblk`, сохранив ёмкость 512 МиБ, серийный
номер `LAB2HOTPLUG`, метку ext4 и UUID файловой системы. Идентификатор
загрузки изменился на `51e760af-4cc1-4413-be10-e4544caaad5f`, что
подтверждает новый запуск гостевой ОС.

После запуска файловая система ещё не была смонтирована. Она подключена
повторно по UUID, затем прочитан тестовый файл:

```bash
sudo mount \
  /dev/disk/by-uuid/ee3ebf03-a560-4945-bece-3dc05a9c3427 \
  /mnt/lab2-hotplug
findmnt /mnt/lab2-hotplug
cat /mnt/lab2-hotplug/proof.txt
sha256sum /mnt/lab2-hotplug/proof.txt
```

Содержимое файла и его SHA-256 совпали с результатом до перезапуска;
проверка `sha256sum -c` завершилась сообщением `proof.txt: OK`.
Таким образом, подтверждены горячее подключение, сохранение устройства
в конфигурации и сохранность данных после полного перезапуска VM.

#figure(image("screenshots/52-extra-hotplug-after-reboot.png", width: 100%), caption: [После нового запуска Fedora диск vdc остался подключён; boot_id изменился, содержимое файла и SHA-256 сохранились])

Параметр `--config` сохраняет подключение виртуального устройства, но
не настраивает автоматическое монтирование файловой системы внутри гостя.
В этой проверке `/etc/fstab` не изменялся; после запуска использовано ручное
монтирование по UUID. Новый qcow2-диск оставлен подключённым к VM.

Подтверждения выполнения сохранены в `evidence/extra-hotplug-attach.txt`,
`evidence/extra-hotplug-filesystem.txt`, `evidence/extra-hotplug-restart.txt`
и `evidence/extra-hotplug-after-reboot.txt`. Постоянный XML домена находится
в `evidence/extra-hotplug-domain.xml`.
