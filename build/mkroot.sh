set -e
debootstrap --arch=i386 --variant=minbase --components=main,universe bionic rootfs http://archive.ubuntu.com/ubuntu
cat > rootfs/etc/apt/sources.list <<X
deb http://archive.ubuntu.com/ubuntu bionic main universe
deb http://archive.ubuntu.com/ubuntu bionic-updates main universe
deb http://security.ubuntu.com/ubuntu bionic-security main universe
X
cp /etc/resolv.conf rootfs/etc/resolv.conf; cp /etc/hosts rootfs/etc/hosts
mkdir -p rootfs/proc; mount -t proc proc rootfs/proc
printf '#!/bin/sh\nexit 101\n' > rootfs/usr/sbin/policy-rc.d; chmod +x rootfs/usr/sbin/policy-rc.d
export DEBIAN_FRONTEND=noninteractive LC_ALL=C
chroot rootfs apt-get update
chroot rootfs apt-get -y upgrade
chroot rootfs apt-get install -y --no-install-recommends busybox-static nano vim-tiny less file tree htop python3-minimal tcc libc6-dev bsdmainutils procps iproute2 iputils-ping wget curl ca-certificates unzip zip xz-utils bzip2 cowsay fortune-mod fortunes-min sl cmatrix nsnake bastet neofetch figlet bc sudo psmisc lua5.3 jq nmap bash-completion
rm rootfs/usr/sbin/policy-rc.d; umount rootfs/proc
