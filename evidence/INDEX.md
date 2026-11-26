# Соответствие заданию Lab-2.pdf

Внутренние рабочие материалы. Для сдачи используется самодостаточный
report.pdf: результаты и изображения включены в него, отсылок к этой папке нет.

Проверено 24 ноября 2026. Старые логи описывают момент проверки, а не
текущее состояние питания. Скриншоты находятся в `../screenshots/`.

Финальная проверка допа 26 ноября выполнена на my-q35-clone через
последовательную консоль. В текущем PDF используются скриншоты 55–59;
XML до и после смены чипсета и проверка диска — chipset-console-clone-*.
Лабораторная работа сдана. Нижняя таблица также содержит архив прежних проверок.

| Пункты | Подтверждение | Результат / ограничение |
|---|---|---|
| 1–2 | 01-host-disk.png, 14-ubuntu-tools-and-share.png; l1-kvm.xml, l1-svm.txt | Диск 30 ГиБ; итоговая Ubuntu KVM: 8 ГиБ, 10 vCPU, SVM |
| 3–4 | 14-ubuntu-tools-and-share.png; ubuntu-tools-and-share.txt, fedora-iso-sha256.txt | Soft через 9p; ISO Fedora KDE 44 с проверенной SHA-256 |
| 4.1–4.4 | 05-boxes-live.png, 12-nested-kvm.png; nested-kvm.txt | Live-загрузка в Boxes с KVM; затем установка на диск |
| 4.5 | 41-boxes-resources.png, 48-boxes-running-list.png, 49-boxes-libvirt-monitoring.png; boxes-monitoring-runtime.txt, boxes-live-accessibility.txt | Состояние и настройки Boxes; CPU/RAM/диск через libvirt. Встроенные графики в проверенных окнах 49.1 не обнаружены; net.count=0 |
| 4.6–4.7 | 06-helios.png; helios-from-ubuntu.txt | SSH из Ubuntu через CONNECT и forwarded agent; удалённый SSH в Boxes 49.1 недоступен |
| 4.8 | network-recheck-2026-11-24.txt, ubuntu-network.txt | Проверен виртуальный NAT-мост virbr0; физический мост не настроен, хост подключён по Wi-Fi |
| 4.9–4.11 | 07-rdp.png; rdp-live-session.txt, windows10-pro-runtime.txt | RDP из Ubuntu к собственной Windows 10 Pro VM на хосте |
| 5–10 | 35-qemu-image-info.png, 36-qemu-fedora-live.png, 42-qemu-install-success.png, 43-qemu-disk-first-boot.png; qemu-direct-demo.txt | QEMU/KVM; отдельный qcow2 10 ГиБ; установка и загрузка без ISO |
| 11 | qemu-direct-demo.txt, qemu-fullscreen-runtime.txt; 44-qemu-setup-complete.png, 45-qemu-installed-runtime.png, 46-qemu-fullscreen.png, 47-qemu-multicast-mac-rejected.png | Настройка, вход в Plasma и fullscreen проверены. QEMU принимает требуемый MAC; Linux отвергает назначение multicast MAC через ip link |
| 12–18 | 14-ubuntu-tools-and-share.png; ubuntu-tools-and-share.txt, fio-snapshot-runtime.txt | virt-manager, libvirt, права пользователя и аппаратное ускорение |
| 19–22 | 26-extra-disk-10MiB.png, 27-fedora-cpu.png, 28-fedora-memory.png, 21-yandex-virt-manager.png; fio-configuration-and-network.txt | Основная VM, 8 vCPU, 4096 МиБ, второй диск точно 10 МиБ; график CPU |
| 23–26 | 19-before-browser-snapshot.png, 21-yandex-virt-manager.png, 22-yandex-after-rollback.png; fio-snapshot-runtime.txt, fio-yandex-install.txt | Снимок, установка и GUI-запуск браузера в нужной VM; после отката пакет отсутствует |
| 27 | fio-configuration-and-network.txt, network-recheck-2026-11-24.txt | Проверен NAT; другие режимы объяснены в отчёте, но не испытывались |
| 28 | 24-clone-created.png, 25-clone-running.png, 29-virsh-list.png, 30-virsh-start-autostart.png, 32-virsh-shutdown-result.png, 34-virsh-destroy-result.png; clone-runtime.txt, fio-virsh-controls.txt, vm-renamed.txt | virsh и клон; вместо ошибочного stop применяются shutdown/destroy |
| 29–34 | 39-osinfo-windows.png, 40-osinfo-fedora.png; os-all.txt, os-windows.txt, os-fedora.txt, create-fio-command.txt | virt-install 5.1.0, списки ОС, фактический --import с --osinfo |
| 35–37 | 50-ssh-ubuntu-to-fedora.png; fio-snapshot-runtime.txt, fedora-installed-runtime.txt, fedora-installed-wayland.txt, fio-ssh-from-ubuntu.txt, fio-ssh-recheck.txt | Фоновый запуск --noautoconsole; повторный вход SSH из Ubuntu в основную VM после холодного запуска; службы sshd/QGA активны |
| Контрольные вопросы 1–9 | Раздел «Контрольные вопросы» в ../report.typ | Ответы сверены с темами методички; KVM API и сеть дополнены ссылками на документацию |
| Архив: прежний доп о диске, заменён пользователем | 51-extra-hotplug-before-reboot.png, 52-extra-hotplug-after-reboot.png; extra-hotplug-*.txt, extra-hotplug-domain.xml, extra-hotplug-report-archived.typ | Результаты сохранены, в текущий отчёт не включены |
| Актуальный доп: клон с другим machine type | 53-chipset-xml-comparison.png, 54-chipset-q35-guest-boot.png; chipset-source-create.txt, chipset-source-i440fx.xml, chipset-virt-clone.txt, chipset-clone-before.xml, chipset-only-machine-result.txt, chipset-q35-requested.xml, chipset-clone-after.xml, chipset-i440fx-boot.txt, chipset-q35-boot.txt, chipset-q35-kernel.txt | virt-clone выключенной i440FX VM; изменение q35 и PCI-топологии; успешная загрузка Fedora на Q35/ICH9, отдельный диск и новый MAC/UUID, SHA-256 файла совпадает |
