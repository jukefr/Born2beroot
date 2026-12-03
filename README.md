# Born2beroot

42 school Born2beroot Debian server hardening notes and the [`monitoring.sh`](./monitoring.sh) system status script.

![42](https://img.shields.io/badge/42-School-000000?style=flat-square&logo=42&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=flat-square&logo=debian&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
[![License](https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square)](https://github.com/jukefr/Born2beroot/blob/master/LICENSE)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support-FF5E5B?style=flat-square&logo=ko-fi&logoColor=white)](https://ko-fi.com/cmoswipe)

## Monitoring script

[`monitoring.sh`](./monitoring.sh) collects architecture, physical/virtual CPU counts, RAM and disk usage, CPU load via `mpstat`, last boot time, LVM status, active TCP connections, logged-in users, IP/MAC address, and sudo command count for scheduled `wall` broadcasts.

## Debian setup notes

Switch to root before running the commands below:

```shell
su -
```

## 1. sshd config

### /etc/ssh/sshd_config
ssh server settings

```shell
  Port 4242          # port
  PermitRootLogin no # disallow root
```

forward port via virtualbox settings

## 2. ufw
firewall stuff

```shell
  apt install ufw            # install ufw
  ufw default deny incoming  # deny all incoming by default
  ufw default deny outgoing  # deny all outgoing by default (do this once you are done with everything)
  ufw allow 4242             # allow port 4242
  ufw enable                 # enable the firewall
  ufw status verbose         # check stuff
```

### a. static ip
to not have the dhclient take up a port (and possibly be wrong as per the subject) you need to set
your network interface to a static ip instead of dhcp google how to do that (hint `/etc/network/interfaces`)

```shell
  ip addr
  ip route
  # these two will tell you all you need to know
```

- https://www.cyberciti.biz/faq/setting-up-an-network-interfaces-file/

## 3. hostname

change `sudo hostnamectl set-hostname <hostname>` and the value in `/etc/hosts`

## 4. password policy

### chage
set password aging for a specific user that already exists

```shell
  chage -M <days> <username> # password expires in
  chage -m <days> <username> # minimum days to change after change
  chage -W <days> <username> # warning before expiry
  chage -l <username>        # check settings for a user
```

### /etc/login.defs
set default password reset policy for new users
- `PASS_MAX_DAYS`: how many days until password expires
- `PASS_MIN_DAYS`: how many days before it can be changed again
- `PASS_WARN_AGE`: how many days should be warned before need to change

### pwquality
used to password complexity

```shell
  apt install libpam-pwquality
```

- `minlen`: minimum length
- `dcredit`: digits required
- `ucredit`: uppercase required
- `lcredit`: lowercase required
- `maxrepeat`: max consecutive identical character
- `usercheck`: no username in password
- `difok`: number of characters different from last password

### /etc/pam.d/common-password
apply policy
```
  password	requisite			pam_pwquality.so minlen=10 dcredit=-1 ucredit=-1 lcredit=-1 maxrepeat=3 usercheck=1 enforce_for_root
  password	[success=1 default=ignore]	pam_succeed_if.so user = root
  password	requisite			pam_pwquality.so minlen=10 dcredit=-1 ucredit=-1 lcredit=-1 maxrepeat=3 usercheck=1 difok=7
```

the second line will make it so that the third line is skipped for root, which contains the difok 

## 5. sudo configuration

```shell
  apt install sudo
```

### /etc/sudoers
limit tries, set oopsie message, log stuff, require tty, secure paths

```shell
  mkdir -p /var/log/sudo
  chown -R root:root /var/log/sudo
  chmod -R 700 /var/log/sudo
```

```shell
  Defaults passwd_tries=<number>       # amount of retries allowed
  Defaults badpass_message="<message>" # set bad password message
  Defaults log_input,log_output        # enable logging of IO
  Defaults iolog_dir=/var/log/sudo     # log to this dir
  Defaults requiretty                  # only allow sudo from TTY
  Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin"
```

## 6. groups
set groups for the user

```shell
  usermod -a -G sudo <username>
  groupadd user42
  usermod -a -G user42 <username>
```

## 7. monitoring.sh
see `monitoring.sh` file

### dependencies
```shell
  apt install sysstat # because top is not reliable when using a single run
```

### crontab
move the script to `/usr/local/bin/monitoring.sh` for example

then 
```shell
  crontab -e # as root
```

add a line to run the script every 10 minutes
```shell
  */10 * * * * /usr/local/bin/monitoring.sh | wall -n
```

```shell
  systemctl enable cron
  systemctl start cron
```

## 8. bonus

### a. partition schema
i truly recommend doing this on install, 
if you want to do this on an already installed system
i highly recommend some knowledge of how to mount back into
your install from a liveiso and chroot into it to fix things
(because for me everything that could've gone wrong went wrong)

heres what i used mainly
- rename volume https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/6/html/logical_volume_manager_administration/lv_rename#LV_rename
- rename volume group https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/6/html/logical_volume_manager_administration/vg_rename
- more on rename volume group https://askubuntu.com/a/1497791
- change ordering https://blog.stigok.com/2020/11/28/change-lvm-partition-lv-order-lvchange.html
- look up how to resize your home and use the free space to create the extra partitions
- be ready to chroot from a liveiso when stuff goes wrong
- or just do it at install time, save yourself the hassle

### b. wordpress

#### i. lighttpd
```shell
  apt install lighttpd
  systemctl enable lighttpd
  systemctl start lighttpd
  ufw allow 80
  $EDITOR /etc/lighttpd/lighttpd.conf # server.document-root change that to /srv/...
  systemctl restart lighttpd
```

#### ii. mariadb
```shell
  apt install mariadb-server
  systemctl enable mariadb
  systemctl start mariadb
  mysql_secure_installation # [enter] n y y y y y
  mysql
  # CREATE DATABASE wordpress;
  # GRANT ALL PRIVILEGES on wordpress.* TO 'username'@'localhost' IDENTIFIED BY 'password';
  # FLUSH PRIVILEGES;
  # EXIT;
```

#### iii. php
```shell
  apt install php php-fpm php-mysql php-cgi
  systemctl stop apache2
  systemctl disable apache2
  apt remove apache2
  apt autoremove
  $EDITOR /etc/php/8.2/fpm/php.ini # uncomment the line ;cgi.fix_pathinfo=1
  lighttpd-enable-mod fastcgi 
  lighttpd-enable-mod fastcgi-php
  systemctl restart lighttpd
```

#### iv. wordpress
```shell
  mkdir -p /srv/www/html
  cd /srv/www/html
  wget https://wordpress.org/latest.tar.gz
  tar -xvzf latest.tar.gz
  rm latest.tar.gz
  mv wordpress/* .
  rm -rf wordpress
  chown -R www-data:www-data /srv/www
  chmod -R u=rwx,g=rx,o=rx /srv/www
  systemctl restart lighttpd
```
done, don't forget to forward vm:80 to host:8080
then go to http://localhost:8080

### c. extra service (fail2ban)
```shell
  apt install fail2ban
  systemctl enable fail2ban
  systemctl start fail2ban
```
- https://www.digitalocean.com/community/tutorials/how-to-protect-ssh-with-fail2ban-on-ubuntu-20-04
- https://github.com/fail2ban/fail2ban/issues/3292#issuecomment-1142503461

## License

GPL-3.0-or-later. See [LICENSE](./LICENSE).
