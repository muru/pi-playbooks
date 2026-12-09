# pi-playbooks
Playbook for my Raspberry Pi

## Monitored systems

`hosts.yaml` groups hosts as `arch` (pi5, pi, cthulhu) and `ubuntu` (dpi, kl, mh); both are in `monitored`. `argon` (pi5, pi) are the hosts in an Argon One case, which also export fan speed and temperature (needs `argononed` with `argonone-cli --json`).

    ansible-playbook -i hosts.yaml monitoring.yaml --check --diff   # dry run
    ansible-playbook -i hosts.yaml monitoring.yaml -K               # dpi needs a sudo password

- `update-metrics`: pending-update and reboot-required metrics for node_exporter. Arch uses a textfile exporter
  (`checkupdates`, hourly timer plus a pacman hook); Ubuntu uses the stock `prometheus-node-exporter-collectors` apt timer.
- `release-check` (`release-check.yaml`, pi5/cthulhu/dpi): every 6 hours compares software not installed from the
  repositories (Docker images, headscale, GE-Proton) with upstream GitHub releases or ghcr tags and exports
  `software_update_available`. Tracked items are listed per host in `host_vars/`.
- `dell-smm-fans` (group `dell_smm`, cthulhu): loads `dell-smm-hwmon` at boot with `ignore_dmi=1` (the BIOS
  vendor is "Alienware") so node_exporter exports the Aurora R7's CPU/motherboard/video fan speeds. Read-only.
- `power-metrics` (groups `rapl` = cthulhu, `pmic` = pi5): lets node_exporter read the Intel RAPL energy counters
  (tmpfiles + udev rule; the kernel makes them root-only because of CVE-2020-8694) and exports Raspberry Pi 5 PMIC
  rail power (`pmic_power_watts`, `pmic_rail_power_watts`) through a root textfile timer.
- `pq-crypto`: asserts sshd offers a post-quantum key exchange (OpenSSH >= 9.0 defaults to one), enables
  `X25519MLKEM768` in nginx (group `nginx`, needs OpenSSL >= 3.5) and reissues RSA certificates as ECDSA.
