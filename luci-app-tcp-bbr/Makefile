#
# OpenWrt package: luci-app-tcp-bbr
#
# TCP 拥塞控制算法选择（BBR / cubic / reno）
#

include $(TOPDIR)/rules.mk

PKG_LICENSE:=MIT

LUCI_TITLE:=TCP 拥塞控制（BBR/cubic/reno）
LUCI_DEPENDS:=+kmod-tcp-bbr
LUCI_PKGARCH:=all

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
