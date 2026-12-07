# Installing wingej0_OS on the MacBook Air (2020, Intel i3, T2)

NixOS dual-boots with macOS. The Air never compiles anything: the Darter Pro builds
the whole system (including the T2 kernel, which isn't in the t2linux cache for our
nixpkgs) and copies it straight onto the Air's disk over SSH.

Layout on the Air's SSD (nvme0n1):

| Partition          | Size     | Notes                                        |
|--------------------|----------|----------------------------------------------|
| Apple EFI (~300 MB)| existing | **Never touch.** macOS and the firmware use it |
| macOS APFS         | existing | **Never touch**                              |
| `LINUXEFI`         | 1 GB     | FAT32, mounted at `/boot`, systemd-boot      |
| `nixos`            | the rest | ext4, `/`. No swap partition (zram only)     |

The labels `LINUXEFI` and `nixos` match the placeholder
`hosts/macbook-air/hardware-configuration.nix`.

## 0. Darter Pro: build the kernel ahead of time

The T2 kernel takes hours. Start it well before install day:

```sh
cd ~/.dotfiles
nice -n 19 nix build .#nixosConfigurations.macbook-air.config.system.build.toplevel -o ~/air-system
```

The `~/air-system` link keeps the kernel from being garbage-collected by `nh clean`.
As long as `flake.lock` doesn't change, later builds of the Air reuse it.
**Don't run `nix flake update` between now and the install.**

## 1. macOS: prepare the Mac

1. **Back up** with Time Machine, and install pending macOS updates.
2. **Allow Linux to boot.** Shut down, power on holding **⌘R** (Recovery). Menu bar
   → Utilities → **Startup Security Utility**:
   - Secure Boot: **No Security**
   - External Boot: **Allow booting from external media**
   Restart into macOS.
3. **Make room.** Disk Utility → View → **Show All Devices** → select the physical disk
   (the top-level "APPLE SSD…" entry) → **Partition** (not "Add Volume") → **+** →
   name `LINUX`, format **MS-DOS (FAT)**, size about **100 GB** → Apply. This is a
   placeholder; the installer deletes and replaces it.
4. **Stage the Wi-Fi/Bluetooth firmware.** In Terminal:
   ```sh
   curl -O https://wiki.t2linux.org/tools/firmware.sh
   bash firmware.sh
   ```
   Choose **Method 1: copy the firmware to the EFI partition**.
5. **Make the USB installer** (on the Darter Pro). Download the **`t2-iso-minimal`**
   parts from https://github.com/t2linux/nixos-t2-iso/releases, join them, and write
   the ISO with Popsicle:
   ```sh
   cat t2-iso-minimal.iso-part-* > t2-iso-minimal.iso
   ```

## 2. Air: boot the installer

1. Plug in the USB stick (USB-C adapter), power on holding **⌥ (Option)**, choose
   **EFI Boot** (the USB stick).
2. **Wi-Fi.** Load the firmware staged in step 1.4, then connect:
   ```sh
   sudo mkdir -p /lib/firmware/brcm
   sudo get-apple-firmware        # choose the EFI partition / macOS option
   nmtui                          # or: iwctl / wpa_cli, depending on the ISO
   ```
   If Wi-Fi won't come up, USB Ethernet or USB tethering from a phone works too.
3. **Open SSH for the Darter Pro:**
   ```sh
   sudo passwd root               # temporary; only for the live session
   sudo systemctl start sshd
   ip -4 addr                     # note the Air's IP address
   ```
   From the Darter Pro, check `ssh root@<air-ip>` works.

## 3. Air: partition and mount

```sh
lsblk -o NAME,SIZE,FSTYPE,LABEL
sudo cfdisk /dev/nvme0n1
```

In cfdisk:
- Delete **only** the ~100 GB `LINUX` FAT placeholder (check the size!).
- New → **1G** → Type **EFI System**.
- New → rest of the free space → Type **Linux filesystem**.
- Write, quit.

Format and mount (replace `pX`/`pY` with the new partitions from `lsblk`):

```sh
sudo mkfs.fat -F 32 -n LINUXEFI /dev/nvme0n1pX
sudo mkfs.ext4 -L nixos /dev/nvme0n1pY
sudo mount /dev/disk/by-label/nixos /mnt
sudo mkdir -p /mnt/boot
sudo mount -o umask=077 /dev/disk/by-label/LINUXEFI /mnt/boot
sudo nixos-generate-config --root /mnt --show-hardware-config > /tmp/hardware-configuration.nix
```

## 4. Darter Pro: finish the Air's config

1. **Hardware config:**
   ```sh
   cd ~/.dotfiles
   scp root@<air-ip>:/tmp/hardware-configuration.nix hosts/macbook-air/
   ```
   Check it mounts `/` and `/boot` from the new partitions. Set `system.stateVersion`
   in `hosts/macbook-air/configuration.nix` to the value in the Air's
   `/mnt/etc/nixos/configuration.nix` if it differs (or leave it if no file was written).
2. **Firmware repo** (private — the blobs are Apple's):
   ```sh
   mkdir ~/t2-firmware && scp root@<air-ip>:'/lib/firmware/brcm/*' ~/t2-firmware/
   cd ~/t2-firmware && git init && git add . && git commit -m "Apple T2 brcm firmware"
   gh repo create wingej0/t2-firmware --private --source . --push
   ```
   Then in `~/.dotfiles`, uncomment the `t2-firmware` input in `flake.nix` and the
   `./firmware.nix` import in `hosts/macbook-air/default.nix`, and lock only that input:
   ```sh
   cd ~/.dotfiles
   git add -A
   nix flake lock      # adds t2-firmware without updating anything else
   ```
3. **Build** (fast now: the kernel is already in the store from step 0):
   ```sh
   nix build .#nixosConfigurations.macbook-air.config.system.build.toplevel -o ~/air-system
   readlink ~/air-system     # copy this /nix/store/...-nixos-system-macbook-air-... path
   ```
4. **Copy it straight onto the Air's disk** (writes into `/mnt/nix/store`, not the
   live system's RAM):
   ```sh
   nix copy --no-check-sigs --to "ssh://root@<air-ip>?remote-store=local?root=/mnt" ~/air-system
   ```

## 5. Air: install and reboot

```sh
sudo nixos-install --root /mnt --no-channel-copy --no-root-passwd \
  --system /nix/store/<path-from-step-4.3>
sudo nixos-enter --root /mnt -c 'passwd wingej0'
sudo reboot
```

Hold **⌥** at power-on and pick the Linux **EFI Boot** entry. **Control-click** an
entry to make it the default. macOS stays reachable the same way.

## 6. After first boot

On the Air:
```sh
git clone https://github.com/wingej0/wingej0_OS ~/.dotfiles   # nh's flake path
gh auth login
```

From then on, update the Air **from the Darter Pro** (the Air never builds):
```sh
deploy-air            # or: deploy-air <air-ip>
```
`deploy-air` (defined in `home/system/zsh.nix`) builds the Air's system on the
Darter Pro, keeps it as the profile `~/.local/state/nix/profiles/macbook-air` so
garbage collection on the Darter Pro never deletes the T2 kernel, then runs
`nixos-rebuild switch --target-host` against the Air.

### Checks

- [ ] Keyboard, trackpad, Wi-Fi, Bluetooth and audio work
- [ ] `uname -r` shows the `t2` kernel
- [ ] Brightness and volume keys work in GNOME
- [ ] Suspend: close the lid, wait a minute, open it. T2 Macs are known to have
      trouble here; check the t2linux wiki if it doesn't wake
- [ ] ⌥ at power-on still shows macOS, and macOS boots normally

## Troubleshooting (what happened on the first install)

- **Wi-Fi in the installer:** the driver loads at boot before `get-apple-firmware`
  has copied the firmware, fails, and leaves the chip crashed ("Firmware has halted
  or crashed"). Reloading the module doesn't reset it; a PCI reset does:
  ```sh
  sudo modprobe -r brcmfmac_wcc; sudo modprobe -r brcmfmac
  echo 1 | sudo tee /sys/bus/pci/devices/0000:73:00.0/remove
  sudo modprobe brcmfmac feature_disable=0x82000
  echo 1 | sudo tee /sys/bus/pci/rescan
  ```
- **Wi-Fi on the installed system:** this Air has a BCM4377b3 ("fiji" board).
  With offloading on, the chip times out on the first scan. Fixed with
  `options brcmfmac feature_disable=0x82000` (`boot.extraModprobeConfig` in
  `hosts/macbook-air/configuration.nix`).
- **"Failed to update device address ret -52" / p2p errors:** harmless (Wi-Fi
  Direct only).
- **`grep -E` errors:** `grep` is aliased to ripgrep; use `rg -i "a|b"`.
- **First deploy from the Darter Pro fails with "lacks a signature by a trusted
  key":** the Air only trusts root until `nix.settings.trusted-users` (in
  `hosts/macbook-air/configuration.nix`) is deployed. Deploy once as root with an
  SSH key (`ssh-copy-id wingej0@<air-ip>`, then on the Air
  `sudo cp ~/.ssh/authorized_keys /root/.ssh/`, then `--target-host root@<air-ip>`).
- **"REMOTE HOST IDENTIFICATION HAS CHANGED":** expected after the install (the
  live ISO had different host keys at the same IP). Check the fingerprint on the
  Air with `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`, then
  `ssh-keygen -R <air-ip>` on the Darter Pro.
- **Suspend aborts ("System resumed again: Input/output error"):** the Wi-Fi chip
  refuses to suspend. `powerManagement.powerDownCommands`/`resumeCommands` unload
  and reload `brcmfmac` around sleep. Check with
  `cat /sys/power/suspend_stats/success` before and after closing the lid.
  (`intel_iommu=on iommu=pt pm_async=off` are already set by the T2 module.)
- **Repeated "Activation of network connection failed":** the T2's internal USB
  Ethernet interface (MAC `ac:de:48:00:11:22`). Ignored via
  `networking.networkmanager.unmanaged`.
- **Hibernation doesn't work (tested and removed):** with the default mode the
  Mac firmware hangs in the ACPI "platform" step (`/sys/power/pm_test`: freezer and
  devices pass, platform hangs). `HibernateMode=shutdown` gets past that: the image
  is written and restored on the next boot, but the restored session is frozen,
  most likely because the T2 restarts while powered off and t2bce can't pick up
  its old state. The Air uses suspend only (deep sleep drains ~1%/hour).
