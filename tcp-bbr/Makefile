include $(TOPDIR)/rules.mk

PKG_NAME:=tcp-bbr
PKG_VERSION:=1.0
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define Package/tcp-bbr
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Enable BBR TCP congestion control
  DEPENDS:=+kmod-tcp-bbr
endef

define Package/tcp-bbr/description
  BBR congestion control for improved throughput and latency.
endef

define Build/Compile
	true
endef

define Package/tcp-bbr/install
	$(INSTALL_DIR) $(1)/etc/sysctl.d
	$(INSTALL_CONF) $(CURDIR)/files/99-bbr.conf $(1)/etc/sysctl.d/
endef

$(eval $(call BuildPackage,tcp-bbr))
