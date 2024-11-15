# Born2beroot
for debian

to get root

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
  ufw default allow outgoing # allow all outgoing by default
  ufw allow 4242             # allow port 4242
  ufw enable                 # enable the firewall
  ufw status verbose         # check stuff
```

## 3. hostname

change `/etc/hostname` and the value in `/etc/hosts`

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
  */10 * * * * /usr/local/bin/monitoring.sh
```

```shell
  systemctl enable cron
  systemctl start cron
```