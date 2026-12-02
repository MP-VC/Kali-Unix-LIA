# Kali-Unix-LIA
## What is Kali Linux
Kali is a Linux distribution based from Debian. Because it is, it uses the same package manager (Advanced Package Tool, or APT).
Unlike Debian, it is primary used to penetration test networks, find vulnerabilities and monitor incoming and outgoing traffic.
Some security tools, like network services, are disabled, and many amenities or programs, such as NodeJS, will be harder to install.
Because of that, it is not recommended to use it as your daily driver. It is also important to not run random commands without properly understanding it, as it can pose serious consequences.

Kali is recommended for system administrators, those who want to claim bug bounties and cybersecurity analysts.
## How to install
- Install the distribution ISO from the official site : [Kali](https://www.kali.org/get-kali/#kali-platforms)
- Use a tool to make your USB bootable, such as [Ventoy](https://www.ventoy.net/en/index.html)
  - Format the USB using the tool and install the the ISO on it.
- Go to the boot menu on the device you want to install it on then select the USB
- Partition your storage unit and install using the ISO booted from the USB
## What does Kali offer
- Kali comes preinstalled with many tools, such as [John the ripper](https://www.openwall.com/john/), [nmap](https://nmap.org/), [donut](https://github.com/thewover/donut), and many more.

## Why chose Kali over other similar distributions
- Kali has a lot of documentation and has a big community.
- It has built a solid reputation.
- Since it is based on Debian, it has less bloat and is stable.
- The preinstalled tools have been verified and will be very unlikely to cause errors.

## Extra information
Some of the scripts test scripts included will require to enable ports to test

To run script​:           `msfconsole -r ssh_scan.rc`

To enable port 22​:       `sudo systemctl enable ssh`

To start port​ 22:        `sudo systemctl start ssh`

To disable port​ 22:      `sudo systemctl disable ssh`

To stop port 22:         `sudo systemctl stop ssh`
​

For http port testing:   `python3 -m http.server 8080 --bind 127.0.0.1`

For the crontab auto update, you would need to change the script path to where ever it is saved

e.g : `* * * * * /home/username/scripts/update.sh`
