include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-cups
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=H-i-H

LUCI_TITLE:=CUPS 网络打印
LUCI_DESCRIPTION:=网络打印服务
LUCI_DEPENDS:=+luci-base +cups
LUCI_PKGARCH:=all

include $(TOPDIR)/feeds/luci/luci.mk

define Package/luci-app-cups/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
endef
