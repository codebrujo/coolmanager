# coolmanager

coolmanager RPi OS servise controls external fan via pin 15

## Usefull terminal commands

### bash commands to manage pin manually

- pinctrl help
- pinctrl set 15 op dh
- pinctrl get 15
- pinctrl set 15 op dl

### bash command to extract and display temperature manually

cpu=$(</sys/class/thermal/thermal_zone0/temp) && echo "$((cpu/1000))"

### Load CPU

- sudo apt-get install sysbench
- sysbench --test=cpu --cpu-max-prime=200000000 run

## Service files

- coolmanager.sh - management script
- monitor.sh - temperature monitor and debug script
- coolmanager.service - service configuration

## install service

### Commands to install

- for legacy Raspberian OS versions the pinctrl util to be installed from https://github.com/raspberrypi/utils
- git clone https://github.com/codebrujo/coolmanager.git
- cd coolmanager
- chmod -v +x coolmanager.sh
- sudo cp coolmanager.sh /usr/bin/
- sudo cp coolmanager.service /etc/systemd/system/
- sudo systemctl enable coolmanager.service
- sudo systemctl start coolmanager

### Commands to verify

systemctl status coolmanager.service

### Service commands

- systemctl start coolmanager
- systemctl stop coolmanager
- systemctl restart coolmanager

### Fan switch history

On every switch the script writes one line to stdout (`Fan on => 58'C` / `Fan off => 46'C`, visible in `journalctl -u coolmanager`) and the unix time of the switch to `fan_last_on` / `fan_last_off` in the state directory: `COOLMANAGER_STATE_DIR`, `/var/lib/coolmanager` by default. On a Pi booting from an SD card point it to an external disk with a systemd drop-in:

```
sudo systemctl edit coolmanager
[Service]
Environment=COOLMANAGER_STATE_DIR=/srv/storage/coolmanager
```

Thresholds: fan on at 58 °C, off at 46 °C.

### Service run parameters

Also write switches to syslog:
./coolmanager.sh -l

Write output if manually started:
./coolmanager.sh -p
