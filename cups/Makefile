include $(TOPDIR)/rules.mk

PKG_NAME:=cups
PKG_VERSION:=2.4.11
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/OpenPrinting/cups.git
PKG_SOURCE_VERSION:=v$(PKG_VERSION)
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=Apache-2.0
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)
PKG_INSTALL:=1

include $(INCLUDE_DIR)/package.mk

define Package/cups
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Printing
  TITLE:=CUPS printing system
  URL:=https://www.cups.org
  DEPENDS:=+libjpeg +libpng +zlib +libopenssl +libpthread +libacl +avahi-daemon
endef

define Package/cups/description
  The Common Unix Printing System (CUPS) is a modular printing
  system for Unix-like OS. It uses IPP everywhere.
endef

define Package/cups/conffiles
/etc/cups/cupsd.conf
endef

CONFIGURE_ARGS += \
	--disable-audit \
	--disable-dbus \
	--disable-gssapi \
	--enable-avahi \
	--disable-libusb \
	--disable-pam \
	--disable-tls \
	--disable-udev \
	--without-java \
	--without-perl \
	--without-python

define Package/cups/install
	$(INSTALL_DIR) $(1)/usr/lib
	$(CP) $(PKG_INSTALL_DIR)/usr/lib64/libcups*.so* $(1)/usr/lib/
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/sbin/cupsd $(1)/usr/sbin/
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/lpadmin $(1)/usr/bin/ 2>/dev/null || true
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/bin/lpinfo $(1)/usr/bin/ 2>/dev/null || true
	$(INSTALL_DIR) $(1)/etc/cups
	$(INSTALL_CONF) $(PKG_INSTALL_DIR)/etc/cups/cupsd.conf $(1)/etc/cups/ 2>/dev/null || true
	$(INSTALL_CONF) $(PKG_INSTALL_DIR)/etc/cups/mime.types $(1)/etc/cups/ 2>/dev/null || true
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) $(CURDIR)/files/cupsd.init $(1)/etc/init.d/cupsd
endef

$(eval $(call BuildPackage,cups))
