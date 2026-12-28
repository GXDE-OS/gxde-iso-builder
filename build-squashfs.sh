#!/bin/bash
function installWithAptss() {
    if [[ $isUnAptss == 1 ]]; then
        chrootCommand /usr/bin/apt "$@"
    else
        chrootCommand aptss "$@"
    fi
}
function chrootCommand() {
    for i in {1..5};
    do
        sudo env DEBIAN_FRONTEND=noninteractive chroot $debianRootfsPath "$@"
        if [[ $? == 0 ]]; then
            break
        fi
        sleep 1
    done
}
function UNMount() {
    sudo umount "$1/sys/firmware/efi/efivars"
    sudo umount "$1/sys"
    sudo umount "$1/dev/pts"
    sudo umount "$1/dev/shm"
    sudo umount "$1/dev"

    sudo umount "$1/sys/firmware/efi/efivars"
    sudo umount "$1/sys"
    sudo umount "$1/dev/pts"
    sudo umount "$1/dev/shm"
    sudo umount "$1/dev"

    sudo umount "$1/run"
    sudo umount "$1/media"
    sudo umount "$1/proc"
    sudo umount "$1/tmp"
}
function buildDebianRootf() {
    if [[ $1 == loong64 ]] && [[ $2 == "trixie" ]]; then
        sudo debootstrap --no-check-gpg --keyring=/usr/share/keyrings/debian-ports-archive-keyring.gpg \
            --include=debian-ports-archive-keyring,debian-archive-keyring,sudo,vim \
            --arch $1 $2 $debianRootfsPath https://mirrors.loong64.com/debian/
        sudo wget -O $debianRootfsPath/etc/apt/trusted.gpg.d/debian-trixie-loong64.gpg https://loong13.debian.net/keyrings/debian-trixie-loong64.gpg
    else
        if [[ $1 == "mips64el" ]] && [[ $2 == "trixie" ]]; then
            sudo debootstrap --no-check-gpg --arch $1 \
                --include=debian-ports-archive-keyring,debian-archive-keyring,sudo,vim \
                sid $debianRootfsPath https://mips-repo.gxde.top/debian/
        else
            sudo debootstrap --no-check-gpg --arch $1 \
                --include=debian-ports-archive-keyring,debian-archive-keyring,sudo,vim \
                $2 $debianRootfsPath https://mirrors.aliyun.com/debian/
        fi
    fi
}
programPath=$(cd $(dirname $0); pwd)
debianRootfsPath=debian-rootfs
mipsInstallerPath=mipsInstaller

# 参数解析：架构、代号、aptss、pangu/kirin9000c 均可乱序，aptss 可与其他参数同时使用
arch=""
codename=""
device=""
useAptss=0

for arg in "$@"; do
    case "$arg" in
        i386|amd64|arm64|mips64el|loong64|riscv64)
            if [[ -n "$arch" ]]; then
                echo "错误：重复指定架构：$arg" >&2
                exit 1
            fi
            arch="$arg"
            ;;
        tianlu|bixie|lizhi|zhuangzhuang|meimei|hetao)
            if [[ -n "$codename" ]]; then
                echo "错误：重复指定代号：$arg" >&2
                exit 1
            fi
            codename="$arg"
            ;;
        aptss)
            useAptss=1
            ;;
        pangu|kirin9000c)
            if [[ -n "$device" ]]; then
                echo "错误：重复指定设备/平台：$arg" >&2
                exit 1
            fi
            device="$arg"
            ;;
        *)
            echo "错误：无法识别的参数：$arg" >&2
            echo "用法：$0 [架构] [代号] [aptss] [pangu/kirin9000c]，顺序不限" >&2
            exit 1
            ;;
    esac
done

if [[ -z "$arch" ]]; then
    echo 请指定架构：i386 amd64 arm64 mips64el loong64
    echo 还可以代号以构建内测镜像
    echo "如 $0  amd64  [tianlu] [aptss(可选)] [pangu/kirin9000c(可选)] 顺序不限，aptss 可与其他参数同时使用"
    exit 1
fi

export isUnAptss=1
if [[ $useAptss == 1 ]]; then
    export isUnAptss=0
fi

if [[ -d $debianRootfsPath ]]; then
    UNMount $debianRootfsPath
    sudo rm -rf $debianRootfsPath
fi
if [[ -d $mipsInstallerPath ]]; then
    UNMount $mipsInstallerPath
    sudo rm -rf $mipsInstallerPath
fi
sudo rm -rf grub-deb
sudo /usr/bin/apt install debian-archive-keyring debian-ports-archive-keyring -y
sudo /usr/bin/apt install debootstrap  \
    qemu-user-binfmt genisoimage xorriso \
    squashfs-tools -y
# 构建核心系统
set +e
case ${codename} in
    "tianlu")
        buildDebianRootf ${arch} bookworm
        sudo cp $programPath/gxde-temp-bixie.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
    ;;
    "bixie")
        buildDebianRootf ${arch} bookworm
        sudo cp $programPath/gxde-temp-bixie.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
    ;;
    "lizhi")
        buildDebianRootf ${arch} trixie
        sudo cp $programPath/gxde-temp-lizhi.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
        if [[ ${arch} == "mips64el" ]]; then
            sudo cp $programPath/gxde-temp-lizhi-system-mips64el.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
        else
            if [[ ${arch} == loong64 ]]; then
                sudo cp $programPath/gxde-temp-lizhi-system-loong64.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
            else
                sudo cp $programPath/gxde-temp-lizhi-system.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
            fi
        fi
    ;;
    "zhuangzhuang")
        buildDebianRootf ${arch} trixie
        sudo cp $programPath/gxde-temp-lizhi.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
        if [[ ${arch} == "mips64el" ]]; then
            sudo cp $programPath/gxde-temp-lizhi-system-mips64el.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
        else
            if [[ ${arch} == loong64 ]]; then
                sudo cp $programPath/gxde-temp-lizhi-system-loong64.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
            else
                sudo cp $programPath/gxde-temp-lizhi-system.list $debianRootfsPath/etc/apt/sources.list.d/temp-system.list -v
            fi
        fi
    ;;
    "meimei")
        if [[ ! -e /usr/share/debootstrap/scripts/loongnix-stable ]]; then
            sudo cp loongnix /usr/share/debootstrap/scripts/loongnix-stable -v
        fi
        sudo debootstrap --no-check-gpg --arch ${arch} \
            --include=debian-ports-archive-keyring,debian-archive-keyring,sudo,vim \
            loongnix-stable $debianRootfsPath https://pkg.loongnix.cn/loongnix/25
        sudo cp $programPath/gxde-temp-meimei.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
    ;;
    "hetao")
        if [[ ! -e /usr/share/debootstrap/scripts/loongnix ]]; then
                sudo cp crimson /usr/share/debootstrap/scripts/ -v
        fi
        sudo debootstrap --no-check-gpg --arch ${arch} \
            --include=deepin-keyring,sudo,vim \
            crimson $debianRootfsPath https://mirrors.hit.edu.cn/deepin/beige/
        sudo cp $programPath/gxde-temp-hetao.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
        sudo sed -i "s/main/main commercial community/g" $debianRootfsPath/etc/apt/sources.list
    ;;
    *)
        buildDebianRootf ${arch} bookworm
        sudo cp $programPath/gxde-temp-bixie.list $debianRootfsPath/etc/apt/sources.list.d/temp.list -v
    ;;
esac

if [[ ${arch} == "mips64el" ]]; then
    # 因 mips64el 的 EFI 比较特殊，所以我们将使用 loongnix20 的 calamares 来安装配置 GXDE
    if [[ ! -e /usr/share/debootstrap/scripts/DaoXiangHu-stable ]]; then
            sudo cp DaoXiangHu-testing /usr/share/debootstrap/scripts/ -v
    fi
#    sudo debootstrap --no-check-gpg --arch ${arch} \
#            buster $mipsInstallerPath https://mirrors.aliyun.com/debian-archive/debian/
    sudo debootstrap --no-check-gpg --exclude=usr-is-merged,traceroute --arch ${arch} \
            DaoXiangHu-testing $mipsInstallerPath http://ftp.loongnix.cn/os/loongnix/20/mips64el/
    echo "deb [trusted=true] http://ftp.loongnix.cn/os/loongnix/20/mips64el/ DaoXiangHu-testing main contrib non-free" | sudo tee $mipsInstallerPath/etc/apt/sources.list
    echo "gxde-os" | sudo tee $mipsInstallerPath/etc/hostname
    sudo $programPath/pardus-chroot $mipsInstallerPath
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath /usr/bin/apt update -o Acquire::Check-Valid-Until=false
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install wget -y
    sudo chroot $mipsInstallerPath wget https://mirrors.aliyun.com/debian-archive/debian/pool/main/t/traceroute/traceroute_2.1.0-2_mips64el.deb
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install ./traceroute_2.1.0-2_mips64el.deb -y
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath rm -rfv traceroute_2.1.0-2_mips64el.deb
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install dracut -y
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install calamares xserver-xorg-video-loongson xorg lightdm live-task-standard xfce4 -y --fix-missing
    sudo cp $programPath/gxde-temp-bixie.list $mipsInstallerPath/etc/apt/sources.list.d/temp.list -v
    sudo chroot $mipsInstallerPath /usr/bin/apt update -o Acquire::Check-Valid-Until=false
    if [[ ${codename} == "tianlu" ]] || [[ ${codename} == "zhuangzhuang" ]]; then
        sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath /usr/bin/apt install gxde-testing-source -y
        sudo chroot $mipsInstallerPath /usr/bin/apt update -o Acquire::Check-Valid-Until=false
    fi
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install firmware-linux firmware-linux-free firmware-linux-nonfree -y --fix-missing
    sudo env DEBIAN_FRONTEND=noninteractive chroot $mipsInstallerPath apt install calamares-settings-gxde-mips64el gxde-icon-theme plymouth-theme-gxde-logo -y --fix-missing
    sudo chroot $mipsInstallerPath apt clean
    sudo rm -rfv $mipsInstallerPath/usr/share/xfce4/themes/debian/*.svg
    sudo rm -rfv $mipsInstallerPath/usr/share/images/desktop-base/desktop-background
    sudo rm -rfv $mipsInstallerPath/usr/share/images/desktop-base/default
    sudo rm -rfv $mipsInstallerPath/usr/share/images/desktop-base/login-background.svg
    sudo rm -rfv $mipsInstallerPath/usr/share/images/desktop-base/desktop-grub.png
    sudo cp -rv $programPath/EFI-mips64el $mipsInstallerPath/EFI
    UNMount $mipsInstallerPath
    cd $mipsInstallerPath
    mksquashfs * ../installer.squashfs -comp xz
    cd ..
fi

# 修改系统主机名
echo "gxde-os" | sudo tee $debianRootfsPath/etc/hostname
# 写入源
if [[ ${codename} == "" ]] || [[ ${codename} == "tianlu" ]] || [[ ${codename} == "bixie" ]]; then
    if [[ ${arch} == loong64 ]]; then
        sudo cp $programPath/debian-unreleased.list $debianRootfsPath/etc/apt/sources.list -v
    else
        sudo cp $programPath/debian.list $debianRootfsPath/etc/apt/sources.list -v
        #sudo cp $programPath/debian-backports.list $debianRootfsPath/etc/apt/sources.list.d/debian-backports.list -v
        sudo cp $programPath/99bookworm-backports $debianRootfsPath/etc/apt/preferences.d/ -v
    fi
fi
#sudo cp $programPath/os-release $debianRootfsPath/usr/lib/os-release
if [[ ${codename} != "hetao" ]]; then
    sudo sed -i "s/main/main contrib non-free non-free-firmware/g" $debianRootfsPath/etc/apt/sources.list
fi


set +e
# 安装应用

sudo $programPath/pardus-chroot $debianRootfsPath
chrootCommand /usr/bin/apt update -o Acquire::Check-Valid-Until=false
chrootCommand /usr/bin/apt install debian-ports-archive-keyring debian-archive-keyring -y
chrootCommand /usr/bin/apt install sudo vim -y
chrootCommand /usr/bin/apt install gxde-source gxde-desktop-base -y
chrootCommand rm -rfv /etc/apt/sources.list.d/temp.list
chrootCommand /usr/bin/apt update -o Acquire::Check-Valid-Until=false
if [[ ${codename} == "tianlu" ]] || [[ ${codename} == "zhuangzhuang" ]]; then
    chrootCommand /usr/bin/apt install gxde-testing-source -y
    chrootCommand /usr/bin/apt update -o Acquire::Check-Valid-Until=false
fi
chrootCommand /usr/bin/apt install aptss -y
chrootCommand aptss update -o Acquire::Check-Valid-Until=false


# 
installWithAptss install gxde-desktop --install-recommends -y
chrootCommand dpkg-reconfigure gxde-session-ui
if [[ ${arch} != "mips64el" ]]; then
	installWithAptss install calamares-settings-gxde --install-recommends -y
else
	#installWithAptss install calamares-settings-gxde-mips64el --install-recommends -y
	installWithAptss install dracut calamares --install-recommends -y
	cp -rv $programPath/EFI-mips64el $debianRootfsPath/EFI
fi
if [[ ${codename} == "hetao" ]]; then
    # 安装该包以正常运行 dtk6 应用
    installWithAptss install dde-qt6integration dde-qt6xcb-plugin --install-recommends -y
fi
#else
#    installWithAptss install gxde-installer --install-recommends -y
#fi

sudo rm -rf $debianRootfsPath/var/lib/dpkg/info/plymouth-theme-gxde-logo.postinst
installWithAptss install live-task-recommended live-task-standard live-config-systemd \
    live-boot -y
installWithAptss install live-config-gxde -y
installWithAptss install fcitx5-frontend-all libudisks2-qt5-0 fcitx5 -y
# 当前 GXDE 源提供 WowType 及万象词库的架构是 amd64、arm64、i386；
# 这些架构默认只保留 WowType；其他架构保留 fcitx5-chinese-addons 作为中文输入兜底，
# loong64/riscv64 等待对应版本包发布，mips64el 保留现有输入法。
# 显式安装万象词库，避免构建环境关闭 Recommends 后 ISO 缺少默认词库。
case "${arch}" in
    amd64|arm64|i386)
        installWithAptss install wowtype wowtype-data-wanxiang -y
        ;;
    *)
        installWithAptss install fcitx5-chinese-addons libime-bin -y
        ;;
esac
# 

installWithAptss update -o Acquire::Check-Valid-Until=false

installWithAptss full-upgrade -y

installWithAptss install linglong-bin linglong-box -y

if [[ ${arch} == loong64 ]]; then
    installWithAptss install spark-store -y
    chrootCommand aptss update -o Acquire::Check-Valid-Until=false
    if [[ ${codename} == hetao ]]; then
        installWithAptss install firefox firefox-l10n-all -y
    else
        installWithAptss install firefox-esr firefox-esr-l10n-all -y
    fi
elif [[ ${arch} == amd64 ]]; then
    installWithAptss install spark-store -y
    chrootCommand aptss update -o Acquire::Check-Valid-Until=false
    chrootCommand aptss install firefox-spark -y
    # 安装 APM（琥珀程序管理器），当前仅 amd64/arm64 可用
    chrootCommand aptss install apm -y
    chrootCommand aptss install spark-deepin-cloud-print spark-deepin-cloud-scanner -y
    if [[ ${codename} != "hetao" ]]; then
        installWithAptss install boot-repair -y
    fi
elif [[ ${arch} == arm64 ]]; then
    installWithAptss install spark-store -y
    chrootCommand aptss update -o Acquire::Check-Valid-Until=false
    chrootCommand aptss install firefox-spark -y
    chrootCommand aptss install apm -y
elif [[ ${arch} == "mips64el" ]]; then
    installWithAptss install loongsonapplication -y
    installWithAptss install firefox-esr firefox-esr-l10n-all -y
elif [[ ${arch} == "i386" ]]; then
    installWithAptss install aptss -y
    installWithAptss update -o Acquire::Check-Valid-Until=false
    installWithAptss install firefox-esr firefox-esr-l10n-all -y
    installWithAptss install boot-repair -y
else 
    installWithAptss install aptss -y
    installWithAptss update -o Acquire::Check-Valid-Until=false
    installWithAptss install firefox-esr firefox-esr-l10n-all -y
fi
#if [[ ${arch} == arm64 ]] || [[ ${arch} == loong64 ]]; then
#    installWithAptss install spark-box64 -y
#fi
#chrootCommand /usr/bin/apt install grub-efi-${arch} -y
#if [[ ${arch} != amd64 ]]; then
#    chrootCommand /usr/bin/apt install grub-efi-${arch} -y
#fi
# 卸载无用应用
installWithAptss purge  mlterm mlterm-tiny deepin-terminal-gtk -y
installWithAptss purge deepin-terminal ibus systemsettings -y
# 默认输入法：去掉极点五笔；WowType 架构不再保留 fcitx5 拼音/码表引擎
installWithAptss purge gxde-freewb freewb freewb-fcitx5 -y
case "${arch}" in
    amd64|arm64|i386)
        installWithAptss purge fcitx5-chinese-addons fcitx5-pinyin fcitx5-table fcitx5-pinyin-gui libime-bin -y
        ;;
esac
installWithAptss purge lightdm -y
if sudo test -e "$debianRootfsPath/usr/lib/systemd/system/gxdm.service" && sudo test -x "$debianRootfsPath/usr/bin/gxdm"; then
    echo "/usr/bin/gxdm" | sudo tee "$debianRootfsPath/etc/X11/default-display-manager" > /dev/null
    chrootCommand ln -sf /usr/lib/systemd/system/gxdm.service /etc/systemd/system/display-manager.service
fi
installWithAptss purge deepin-wine8-stable breeze-* mpv ghostty -y
installWithAptss purge onboard onboard-common onboard-data x11vnc -y
# 删除交叉构建时错误生成的内核文件
sudo rm -fv $debianRootfsPath/boot/vmlinuz-* 
sudo rm -fv $debianRootfsPath/boot/initrd.img-* 
# 安装内核
installWithAptss autopurge "linux-image-*" "linux-headers-*" -y
if [[ ${device} == "pangu" ]]; then
    installWithAptss install gxde-pangu-m900-config -y
elif [[ ${device} == "kirin9000c" ]]; then
    installWithAptss install gxde-hisi-9000c-gpu-compat -y
else
    installWithAptss install linux-kernel-gxde-${arch} -y
    installWithAptss install linux-kernel-oldstable-gxde-${arch} -y
fi

# 禁用 nmbd
chrootCommand systemctl disable nmbd
if [[ ${codename} == hetao ]]; then
    installWithAptss install linux-firmware -y
    if [[ ${arch} == loong64 ]]; then
        # 安装 loong gpu 驱动
        installWithAptss install loonggpu-driver -y
    fi
else
    installWithAptss install firmware-linux -y
    installWithAptss install firmware-linux-nonfree -y
fi
installWithAptss install firmware-iwlwifi firmware-realtek -y
installWithAptss install firmware-atheros -y
installWithAptss install firmware-ath9k-htc -y
installWithAptss install firmware-sof-signed -y
installWithAptss install firmware-brcm80211 -y
installWithAptss install firmware-mediatek -y
installWithAptss install firmware-libertas firmware-brcm80211 -y
installWithAptss install firmware-intel-misc firmware-intel-graphics firmware-intel-sound -y
installWithAptss install firmware-cirrus firmware-cavium firmware-ast firmware-bnx2x firmware-bnx2 -y
installWithAptss install grub-common -y
if [[ ${arch} == mips64el ]]; then
    installWithAptss install xserver-xorg-video-loongson -y
fi
# firmware-* 的 dpkg trigger 只会重建当前运行内核的 initrd（在 chroot 中
# 等于最新内核），旧稳定内核的 initrd 会漏掉固件。这里显式重建所有内核。
chrootCommand update-initramfs -u -k all
# 清空临时文件
installWithAptss autopurge fonts-noto-extra fonts-noto-ui-extra fonts-noto-cjk-extra -y
installWithAptss autopurge -y
installWithAptss clean
# 下载所需的安装包
chrootCommand /usr/bin/apt install grub-pc --download-only -y
chrootCommand /usr/bin/apt install grub-efi-${arch} --download-only -y
chrootCommand /usr/bin/apt install grub-efi --download-only -y
chrootCommand /usr/bin/apt install grub-common --download-only -y
chrootCommand /usr/bin/apt install dde-store --download-only -y
chrootCommand /usr/bin/apt install aptss --download-only -y
chrootCommand /usr/bin/apt install cryptsetup-initramfs cryptsetup keyutils --download-only -y


mkdir grub-deb
sudo cp $debianRootfsPath/var/cache/apt/archives/*.deb grub-deb
# 清空临时文件
installWithAptss clean
sudo touch $debianRootfsPath/etc/deepin/calamares
sudo rm $debianRootfsPath/etc/apt/sources.list.d/debian.list -rf
sudo rm $debianRootfsPath/etc/apt/sources.list.d/debian-backports.list -rf
sudo rm -rf $debianRootfsPath/var/log/*
sudo rm -rf $debianRootfsPath/root/.bash_history
sudo rm -rf $debianRootfsPath/etc/apt/sources.list.d/temp.list
sudo rm -rf $debianRootfsPath/etc/apt/sources.list.d/temp-system.list
sudo rm -rf $debianRootfsPath/initrd.img.old
sudo rm -rf $debianRootfsPath/vmlinuz.old
# 卸载文件
sleep 5
UNMount $debianRootfsPath
# 封装
cd $debianRootfsPath
set -e
sudo rm -rf ../filesystem.squashfs
sudo mksquashfs * ../filesystem.squashfs -comp xz
cd ..
#du -h filesystem.squashfs
# 构建 ISO
if [[ ! -f iso-template/${arch}-build.sh ]]; then
    echo 不存在 ${arch} 架构的构建模板，不进行构建
    exit
fi
cd iso-template/${arch}
# 清空废弃文件
# 上一轮可能留下 root 所有的文件（例如 sudo mv 进来的 squashfs），
# 先确保这些目录归当前用户所有，避免普通用户删除失败导致打包中止。
mkdir -p live deb
sudo chown -R "$(id -u):$(id -g)" live deb
rm -rfv live/*
rm -rfv deb/*/
# 添加 deb 包
cd deb
./addmore.py ../../../grub-deb/*.deb
cd ..
# 拷贝内核
# 获取内核数量
kernelNumber=$(ls -1 ../../$debianRootfsPath/boot/vmlinuz-* | wc -l)
vmlinuzList=($(ls -1 ../../$debianRootfsPath/boot/vmlinuz-* | sort -rV))
if [[ $kernelNumber == 0 ]]; then
    kernelNumber=$(ls -1 ../../$debianRootfsPath/boot/vmlinux-* | wc -l)
    vmlinuzList=($(ls -1 ../../$debianRootfsPath/boot/vmlinux-* | sort -rV))
fi
initrdList=($(ls -1 ../../$debianRootfsPath/boot/initrd.img-* | sort -rV))
for i in $( seq 0 $(expr $kernelNumber - 1) )
do
    if [[ $i == 0 ]]; then
        cp ../../$debianRootfsPath/boot/${vmlinuzList[i]} live/vmlinuz -v
        cp ../../$debianRootfsPath/boot/${initrdList[i]} live/initrd.img -v
    fi
    if [[ $i == 1 ]]; then
        cp ../../$debianRootfsPath/boot/${vmlinuzList[i]} live/vmlinuz-oldstable -v
        cp ../../$debianRootfsPath/boot/${initrdList[i]} live/initrd.img-oldstable -v
    fi
done
if [[ ! -f live/initrd.img-oldstable ]] ;then
    cp live/initrd.img live/initrd.img-oldstable
fi
if [[ ! -f live/vmlinuz-oldstable ]] ;then
    cp live/vmlinuz live/vmlinuz-oldstable
fi
if [[ ${arch} == "mips64el" ]]; then
    sudo mv ../../installer.squashfs live/filesystem.squashfs -v
    sudo mv ../../filesystem.squashfs live/system.img -v
else
    sudo mv ../../filesystem.squashfs live/filesystem.squashfs -v
fi
cd ..
bash ${arch}-build.sh
mv gxde.iso ..
cd ..
du -h gxde.iso
