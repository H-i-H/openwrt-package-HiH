include $(TOPDIR)/rules.mk

PKG_NAME:=vlmcsd
PKG_VERSION:=998
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/Wind4/vlmcsd.git
PKG_SOURCE_VERSION:=svn$(PKG_VERSION)
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)

include $(INCLUDE_DIR)/package.mk

define Package/vlmcsd
  SECTION:=net
  CATEGORY:=Network
  TITLE:=KMS emulator
  URL:=https://github.com/Wind4/vlmcsd
endef

define Package/vlmcsd/description
  Portable open-source KMS emulator for Windows activation.
endef

TARGET_CFLAGS += -DNO_SIGHUP

MAKE_FLAGS += \
	CC="$(TARGET_CC)" \
	OPTIMISE="$(TARGET_CFLAGS)"

define Package/vlmcsd/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/vlmcsd $(1)/usr/bin/
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) $(CURDIR)/files/vlmcsd.init $(1)/etc/init.d/vlmcsd
endef

$(eval $(call BuildPackage,vlmcsd))
