include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-shadow-tls
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=H-i-H

LUCI_TITLE:=Shadow-TLS 代理
LUCI_DESCRIPTION:=TLS 流量伪装代理
LUCI_DEPENDS:=+luci-base +shadow-tls
LUCI_PKGARCH:=all

include $(TOPDIR)/feeds/luci/luci.mk

define Package/luci-app-shadow-tls/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
endef
