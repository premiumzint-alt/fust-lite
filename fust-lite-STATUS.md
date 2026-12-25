# สถานะโปรไฟล์ fust-os Lite

วันที่ 25 ธันวาคม 2026 (อัปเดตหลังตรวจกับ `ghcr.io/ublue-os/base-main:44` และ repo Fedora 44 จริง)

## เป้าหมาย

ทำ image ของ fust-os รุ่น lite สำหรับเครื่อง MLLSE M2 Pro (Intel Pentium J3710, RAM 8GB, SSD 128–256GB) บนฐาน Fedora 44

## สิ่งที่ทำและแก้ไขแล้วใน repo

| ไฟล์ | สิ่งที่เปลี่ยน |
|---|---|
| `.github/workflows/fust-lite.yml` (ใหม่) | workflow `workflow_dispatch` สำหรับคอมไพล์ Fust tools, เตรียม firmware, ตรวจ context dirs, ติดตั้ง `podman` หากยังไม่มี, build ด้วย `BASE_IMAGE_NAME=base`, `BUILD_LITE=TRUE`, `IMAGE_NAME=fust-lite`, `IMAGE_VENDOR=${GITHUB_REPOSITORY_OWNER}` และตรวจ `bootc container lint`, แพ็กเกจ LXQt+Xorg, การถอดแพ็กเกจ trim, `os-release` และ `image-info.json` |
| `fust-os/Containerfile` | เพิ่ม `ARG BUILD_LITE="FALSE"` ทั้งระดับบนและใน stage `bazzite` (ค่าเริ่มต้นไม่เปลี่ยนพฤติกรรม image เดิม) |
| `fust-os/build_files/bazzite/build.sh` | แยก `cp /tmp/system_files/desktop/"$BASE_IMAGE_NAME"/*` ให้ทำงานเมื่อมีไดเรกทอรีเท่านั้น, ข้าม `05-valve-patches.sh` และ `08-install-steam-lutris.sh` เมื่อ `BUILD_LITE=TRUE`, และย้าย `06b-lite-trim.sh` ไปรัน **หลัง** `07-install-packages.sh` เพื่อให้ถอดแพ็กเกจที่ `07` ติดตั้งได้จริง |
| `fust-os/build_files/bazzite/06-global-remove.sh` | เพิ่ม `else REMOVE_ALL=( "${REMOVE_GLOBAL[@]}" )` สำหรับ `BASE_IMAGE_NAME=base` |
| `fust-os/build_files/bazzite/06b-lite-trim.sh` (ใหม่, `0755`) | ถอดแพ็กเกจ 11 รายการเมื่อ `BUILD_LITE=TRUE` (`waydroid`, `rocm-opencl`, `rocm-clinfo`, `rocm-smi`, `amdsmi`, `edk2-ovmf`, `libcec`, `linux-cec`, `inputattach-cec-units`, `cockpit-podman`, `cockpit-files`) เฉพาะตัวที่ติดตั้งอยู่ |
| `fust-os/build_files/bazzite/10-configure-desktops.sh` | เมื่อ `BASE_IMAGE_NAME == "base"` ให้เรียก `configure-lxqt.sh` |
| `fust-os/build_files/bazzite/desktop_env/configure-lxqt.sh` (ใหม่, `0755`) | ติดตั้ง `sddm`, `openbox`, `xorg-x11-server-Xorg`, `xorg-x11-drv-libinput`, `lxqt-session`, `lxqt-panel`, `lxqt-config`, `lxqt-runner`, `lxqt-policykit`, `lxqt-notificationd`, `lxqt-powermanagement`, `pcmanfm-qt`, `qterminal`, `network-manager-applet` และเปิด `sddm.service` + `graphical.target` |
| `fust-os/build_files/bazzite/12-finalize.sh` | เช็คไฟล์ก่อน `cp` ของ `/usr/lib/libdrm.so.2` (ไม่มีใน `base-main:44` เมื่อไม่ลง 32-bit gaming stack) และ `/usr/lib64/libdrm.so.2`, ข้ามการแก้ `steam.desktop` เมื่อ `BUILD_LITE=TRUE`, เช็คไฟล์ก่อน `desktop-file-edit`, `/etc/bluetooth/input.conf`, `/etc/tuned/ppd.conf` (ไม่มีใน `base-main:44`), และเช็คไฟล์ systemd unit ก่อน `systemctl` สำหรับ `waydroid-container.service`, `ntfs-nag.service`, `dmemcg-booster-system.service`, `dmemcg-booster-user.service` |
| `fust-os/build_files/image-info.sh` | เมื่อ `BUILD_LITE=TRUE` ตั้งค่า placeholder `IMAGE_NAME` / `IMAGE_PRETTY_NAME` เป็น `fust-lite` และ `VARIANT="Lite"` ส่วน build ปกติกัน `VARIANT="${VARIANT:-}"` ไม่ให้ล้มจาก `set -u` และคงค่า `Bazzite` เดิมทั้งหมด |
| `fust-os/system_files/desktop/shared/usr/libexec/bazzite-user-setup` | เปลี่ยน `else` เป็น `elif [[ $BASE_IMAGE_NAME =~ "silverblue" ]]; then` เพื่อไม่ให้ `base` รันคำสั่งของ GNOME (`gnome-extensions`, `dconf`) ตอนผู้ใช้ login |
| `fust-os/installer/lite_flatpaks/flatpaks` (ใหม่) | รายการ Flatpak เริ่มต้น 3 ตัว: Firefox, Flatseal, Warehouse |
| `/home/antigravity/fust-lite.patch` | patch รวมทุกไฟล์ (รวม `.github/workflows/fust-lite.yml` และ file mode `100755`) ตรวจกับ clean clone ของ `HEAD` (`3d77e82`) ด้วย `git apply --check` และ `git apply` ผ่านแล้ว |

## สิ่งที่ตรวจยืนยันแล้ว (มีหลักฐานจาก image และ repo จริง)

- **Base image**: `ghcr.io/ublue-os/base-main:44` มีอยู่จริงและดึงได้ (`sha256:cbc24b71350ac4fb91d44c8e27fc7dc71c16e4bd6265b085be034193d8f2e7be`, เวอร์ชัน `44.20261204`, `containers.bootc=1`) รวมถึง `akmods`, `akmods-extra`, `akmods-nvidia-open` tag `ogc-44-7.2.6-ogc3.1.fc44.x86_64` มีอยู่จริงครบ
- **แพ็กเกจใน `base-main:44`**:
  - มีติดตั้งอยู่แล้ว: `bluez-5.88-1.fc44.x86_64` (มี `/etc/bluetooth/input.conf`), `nvtop-3.4.0-1.fc44.x86_64`, `firefox-161.0-1.fc44.x86_64`, `firefox-langpacks`, `htop`, `ublue-os-update-services`, `flatpak`, `plymouth`, `desktop-file-utils`, `gtk-update-icon-cache`, `xorg-x11-server-Xwayland`
  - ไม่มีใน `base-main:44`: `tuned`, `tuned-ppd` (ไม่มี `/etc/tuned/ppd.conf`), `switcheroo-control`, `xorg-x11-server-Xorg`, `xorg-x11-drv-libinput`, `/usr/lib/libdrm.so.2` (32-bit), และตัวแปร `VARIANT` ใน `/usr/lib/os-release`
- **แพ็กเกจ LXQt + Openbox + Xorg + SDDM ใน Fedora 44**: ยืนยันชื่อแพ็กเกจทั้ง 14 ตัวด้วย `dnf5 repoquery` และจำลอง `dnf5 install --assumeno` ใน `base-main:44` แล้ว คำนวณ dependency ผ่านครบ (รวม 210 แพ็กเกจ รองรับทั้ง X11+Openbox และ Wayland Miriway)
- **Dependency ของ `06b-lite-trim.sh` กับ service ที่เปิดอยู่**: ตรวจ `dnf5 repoquery --requires` และ `--whatrequires` แล้ว ยืนยันว่า `greenboot`, `greenboot-default-health-checks`, `uupd`, `bazzite-updater`, `tailscale`, และ `cockpit` (`cockpit-system`, `cockpit-networkmanager`, `cockpit-storaged`, `cockpit-bridge` + `cockpit-container`) ไม่ได้พึ่งพาแพ็กเกจทั้ง 11 ตัวที่ถอดออก
- **`IMAGE_NAME=fust-lite`, `os-release` และ update path**: ทดสอบรัน `image-info.sh` จริงภายใน container `base-main:44` แล้ว ได้ค่า `fust-lite` ถูกต้องทั้งใน `/usr/lib/os-release`, `/etc/system-release`, และ `/usr/share/ublue-os/image-info.json`; ตรวจ binary/unit ของ `uupd` แล้วพบว่าเรียก `bootc` โดยตรงตาม image reference ที่ deploy จึงไม่พาระบบกลับไปดึง image ของ Bazzite
- **Syntax และ static check**: ผ่าน `bash -n` ทุกสคริปต์, ผ่าน `shellcheck` ทั้งโฟลเดอร์ `fust-os/build_files` แบบไม่มี warning, ผ่านการ parse YAML ของ `.github/workflows/fust-lite.yml`, และผ่าน `git apply --check`

## สิ่งที่ยังไม่ได้ตรวจ / ยังไม่ได้รันจริง

1. **ยังไม่ได้รัน full image build (`podman build`) จนจบ**:
   - ในเครื่อง VM ปัจจุบันไม่มีสิทธิ์ root `sudo podman` (ใช้ `sudo` ได้เฉพาะ `apt-get`) และไม่มี `/etc/subuid` สำหรับ rootless multi-UID build
   - ผู้ใช้เลือกชะลอการส่งขึ้น GitHub Actions ไว้ก่อน จึงยังไม่มี log การรัน `.github/workflows/fust-lite.yml` จริง
2. **ยังไม่ได้เช็ค firmware ของเครื่อง MLLSE M2 Pro (Intel Pentium J3710)**:
   - ต้องรัน `cat /sys/firmware/efi/fw_platform_size` บนเครื่องจริงเพื่อยืนยันว่าเป็น `64` (64-bit UEFI) หากเป็น `32` จะบูต image `x86_64` มาตรฐานไม่ได้โดยตรง
3. **สิ่งที่ยังไม่ได้ทำตามขอบเขตรอบนี้**:
   - ISO / installer สำหรับ lite และ boot test (QEMU หรือ USB เครื่องจริง)
   - วัดค่า RAM จริงหลังบูต
   - เปรียบเทียบหรือเปลี่ยน kernel (ยังใช้ `ogc` เดิม)
   - ปรับ `build.py`, Secure Boot key ของตัวเอง, และ branding/ลิขสิทธิ์ส่วนที่เหลือ (เช่นโลโก้, URL ใน `os-release`, MOTD)

## ขั้นตอนต่อไป

1. นำ `fust-lite.patch` ไป commit/push ขึ้น repo บน GitHub แล้วสั่งรัน workflow `Fust OS Lite` (`workflow_dispatch`)
2. ตรวจ log ของขั้นตอน `Build lite image` และ `Check image` (`bootc container lint`) หากมีขั้นใดล้มให้แก้ตาม log จริง
3. ตรวจ `cat /sys/firmware/efi/fw_platform_size` บนเครื่อง MLLSE M2 Pro จริง
4. สร้าง ISO/qcow2 จาก image ที่ build ผ่าน แล้วทดสอบบูตและวัดการใช้ RAM จริง
