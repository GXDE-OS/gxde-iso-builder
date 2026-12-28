# GXDE OS 安装镜像构建工具（GXDE ISO Builder）

Scripts and toos used to build GXDE OS ISO/Linux Kernel.  

Usage: ./build-squashfs.sh -h
  
支持从 debootstrap 开始从 0 构建出可供安装的 GXDE OS ISO 镜像  
同时支持使用 qemu-user-static + binfmt-support 跨架构生成 ISO  
目前支持 amd64、arm64 安装镜像的构建；WowType 在 amd64、arm64、i386 镜像中随 ISO 安装，并同时带上万象词库
这些架构的默认输入法只有 WowType 和键盘，不安装 fcitx5 拼音、fcitx5 码表引擎和极点五笔；其他架构保留
fcitx5-chinese-addons 作为中文输入兜底。
同时也会安装常用的应用，并对生成的 rootfs 进行调优以获得更好的体验，包括但不限于设置国内镜像源、配置语言等等  

飞腾专用包 需要改 内核 需要在打包之前 手动安装 键盘驱动
