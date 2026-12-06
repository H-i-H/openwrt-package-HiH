include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-rustdesk-server
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=H-i-H

LUCI_TITLE:=RustDesk 远程桌面
LUCI_DESCRIPTION:=远程桌面服务端
LUCI_DEPENDS:=+luci-base +rustdesk-server
LUCI_PKGARCH:=all

include $(TOPDIR)/feeds/luci/luci.mk

define Package/luci-app-rustdesk-server/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
endef
