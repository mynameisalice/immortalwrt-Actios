#!/bin/bash
# DIY脚本
# https://github.com/P3TERX/Actions-OpenWrt
# 文件名: diy-part2.sh
# 功能说明: OpenWrt DIY脚本第2部分（更新feeds之后）
# 版权: (c) 2019-2024 P3TERX <https://p3terx.com>
# 基于 MIT 开源协议，详见 /LICENSE

# 修改默认IP地址
#sed -i 's/192.168.1.1/192.168.100.1/g' package/base-files/files/bin/config_generate


# 修改默认主题为 argon（路径不存在时跳过，不中断编译）
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile 2>/dev/null || true

# 启用 IPv4 策略路由（直接写入内核 platform config，绕过 make defconfig 的依赖检查）
# CONFIG_KERNEL_IP_ADVANCED_ROUTER 在 OpenWrt Config.in 中无对应 wrapper，必须用此方式
for cfg in target/linux/msm89xx/config-*; do
  [ -f "$cfg" ] || continue
  sed -i '/CONFIG_IP_ADVANCED_ROUTER/d;/CONFIG_IP_MULTIPLE_TABLES/d' "$cfg"
  echo 'CONFIG_IP_ADVANCED_ROUTER=y' >> "$cfg"
  echo 'CONFIG_IP_MULTIPLE_TABLES=y' >> "$cfg"
done

# 应用高通 410 (MSM8916) 内核稳定性补丁：
# 819: 修复绑定 rpmsg_chrdev 到 DIAG 通道时 eptdev 空指针内核崩溃
# 822: 修复基带 SSR 重启时 qcom_smd 轮询器释放竞争导致的系统重启
# 850: 修复基带重启后 bam-dmux 报 Channel already open 导致 4G 数据面卡死
if [ -d "$GITHUB_WORKSPACE/patches/msm89xx" ] && [ -d "target/linux/msm89xx/patches-6.12" ]; then
  cp -fv "$GITHUB_WORKSPACE/patches/msm89xx/"*.patch target/linux/msm89xx/patches-6.12/
fi


# 临时添加的插件
# git clone https://github.com/lkiuyu/luci-app-cpu-perf package/luci-app-cpu-perf
# git clone https://github.com/lkiuyu/luci-app-cpu-status package/luci-app-cpu-status
# git clone https://github.com/gSpotx2f/luci-app-cpu-status-mini package/luci-app-cpu-status-mini
# git clone https://github.com/lkiuyu/luci-app-temp-status package/luci-app-temp-status
# git clone https://github.com/lkiuyu/DbusSmsForwardCPlus package/DbusSmsForwardCPlus
