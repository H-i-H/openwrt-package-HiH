include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-ddns-go
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=H-i-H

LUCI_TITLE:=DDNS-GO 动态域名
LUCI_DESCRIPTION:=自动更新动态域名解析
LUCI_DEPENDS:=+luci-base +ddns-go
LUCI_PKGARCH:=all

include $(TOPDIR)/feeds/luci/luci.mk

define Package/luci-app-ddns-go/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
endef
