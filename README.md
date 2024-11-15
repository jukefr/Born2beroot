# Born2beroot
for debian

## 1. sshd config

### /etc/ssh/sshd_config
ssh server settings

```shell
  Port 4242          # port
  PermitRootLogin no # disallow root
```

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

## 3. password policy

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

### /etc/security/pwquality.conf
used to password complexity
- `minlen`: minimum length
- `dcredit`: digits required
- `ucredit`: uppercase required
- `lcredit`: lowercase required
- `maxrepeat`: max consecutive identical character
- `reject_userpass`: no username in password
- `difok`: number of characters different from last password

### /etc/pam.d/common-password
apply policy to all users

also allows to set max number of retries
```
  password requisite pam_pwquality.so retry=3
```
