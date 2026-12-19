#!/bin/sh
# First stage: the disk image is read-only, so put a writable layer on top of it.
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
if [ "$1" != 2 ]; then
  mount -t tmpfs -o size=75% tmpfs /mnt
  mkdir /mnt/up /mnt/work /mnt/new
  mount -t overlay -o lowerdir=/,upperdir=/mnt/up,workdir=/mnt/work overlay /mnt/new
  busybox mount -o move /dev /mnt/new/dev
  cd /mnt/new && pivot_root . media && exec chroot . /sbin/webinit 2 <dev/console >dev/console 2>&1
fi
ok() { printf '[  \033[32mOK\033[0m  ] %s\n' "$1"; }
mount -t proc proc /proc; mount -t sysfs sys /sys
mkdir -p /dev/pts /dev/shm; mount -t devpts -o gid=5,mode=620,ptmxmode=666 devpts /dev/pts
mount -t tmpfs tmpfs /dev/shm; mount -t tmpfs tmpfs /run; mount -t tmpfs -o mode=1777 tmpfs /tmp
busybox umount -l /media 2>/dev/null
ln -sf /proc/self/fd /dev/fd; ln -sf /proc/mounts /etc/mtab; mkdir -p /run/sudo
ok "Mounted system folders"
hostname linux; ip link set lo up
ok "Started local network"
mount -t 9p -o trans=virtio,version=9p2000.L,msize=131072 host9p /home/user && ok "Mounted /home/user"
# "net=on" is passed by the web page when the internet setting is on.
if [ "$net" = on ]; then
  eth=$(ls /sys/class/net | grep -m1 "^eth")
  [ -n "$eth" ] && { ip link set "$eth" up; busybox udhcpc -b -S -i "$eth" -t 20 -T 2 -s /usr/share/udhcpc/web.script >/dev/null 2>&1 & ok "Started internet connection"; }
fi
[ -n "$TZ" ] && echo "export TZ='$TZ'" > /etc/profile.d/tz.sh
for f in /etc/skel/.[a-z]*; do [ -e "/home/user/${f##*/}" ] || { cp "$f" /home/user/; chown 1000:1000 "/home/user/${f##*/}"; }; done
for n in 0 1 2 3; do
  ([ $n = 0 ] || sleep 4; while :; do setsid busybox getty -n -l /usr/local/bin/web-login 115200 "hvc$n" xterm-256color; sleep 1; done) </dev/null >/dev/null 2>&1 &
done
# ttyS1 is the link to the web page: window sizes and clock in, "open" requests out.
stty -F /dev/ttyS1 raw -echo; chmod 666 /dev/ttyS1
exec 3<>/dev/ttyS1
echo ready >&3
while :; do
  while read -r cmd a b c <&3; do
    case "$cmd" in
      size) stty -F "/dev/hvc$a" rows "$b" cols "$c" ;;
      time) date -s "@$a" >/dev/null ;;
    esac
  done 2>/dev/null
  sleep 1
done
