set -e
cp -a overlay/. rootfs/; chown -R 0:0 rootfs/etc/sudoers.d rootfs/sbin/webinit rootfs/usr/local
echo linux > rootfs/etc/hostname; echo "127.0.0.1 localhost linux" > rootfs/etc/hosts; : > rootfs/etc/resolv.conf
grep -q ^user: rootfs/etc/passwd || chroot rootfs useradd -m -u 1000 -s /bin/bash user
chroot rootfs passwd -d user >/dev/null
rm -f rootfs/etc/update-motd.d/*; sed -i '/HISTCONTROL/!b' rootfs/etc/skel/.bashrc
grep -q 'cat /etc/motd' rootfs/etc/profile || echo 'cat /etc/motd' >> rootfs/etc/profile
rm -f disk.img site/disk.*
mksquashfs rootfs disk.img -comp zstd -Xcompression-level 19 -b 256K -noappend -quiet -no-progress
mkdir -p site; split -b 20M -d -a 1 disk.img site/disk.
ls -la site
