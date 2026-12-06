include $(TOPDIR)/rules.mk

PKG_NAME:=rustdesk-server
PKG_VERSION:=1.1.9
PKG_RELEASE:=4

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/rustdesk/rustdesk-server.git
PKG_SOURCE_VERSION:=$(PKG_VERSION)
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=AGPL-3.0
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)
PKG_BUILD_DEPENDS:=golang/host

include $(INCLUDE_DIR)/package.mk

ifeq ($(ARCH),x86_64)
  RUST_TARGET:=x86_64-unknown-linux-musl
else ifeq ($(ARCH),aarch64)
  RUST_TARGET:=aarch64-unknown-linux-musl
else ifeq ($(ARCH),arm)
  RUST_TARGET:=armv7-unknown-linux-musleabihf
else ifeq ($(ARCH),i386)
  RUST_TARGET:=i686-unknown-linux-musl
else
  RUST_TARGET:=$(ARCH)-unknown-linux-musl
endif

RUST_T_UPPER:=$(shell echo $(RUST_TARGET) | tr "a-z-" "A-Z_")
RUST_T_LOWER:=$(shell echo $(RUST_TARGET) | tr "-" "_")

define Package/rustdesk-server
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Remote Access
  TITLE:=RustDesk Server (hbbs + hbbr)
  URL:=https://github.com/rustdesk/rustdesk-server
  DEPENDS:=+libpthread
endef

define Package/rustdesk-server/description
  Self-hosted RustDesk server: hbbs (ID/Rendezvous) + hbbr (Relay).
endef

define Build/Prepare
	$(call Build/Prepare/Default)
	printf '%s\n' \
		'#include <fcntl.h>' \
		'#include <stdio.h>' \
		'#include <unistd.h>' \
		'int open64(const char*p,int f,mode_t m){return open(p,f,m);}' \
		'FILE*fopen64(const char*p,const char*m){return fopen(p,m);}' \
		'off_t lseek64(int fd,off_t o,int w){return lseek(fd,o,w);}' \
		> $(PKG_BUILD_DIR)/alias.c
	$(TARGET_CC) -c $(PKG_BUILD_DIR)/alias.c -o $(PKG_BUILD_DIR)/alias.o
	mkdir -p $(PKG_BUILD_DIR)/.cargo $(PKG_BUILD_DIR)/bin
	printf '[target.%s]\nlinker = "%s"\nrustflags = ["-C", "target-feature=-crt-static", "-C", "link-arg=-lm", "-C", "link-arg=-lpthread", "-C", "link-arg=-lstdc++", "-C", "link-arg=%s/alias.o"]\n' \
		'$(RUST_TARGET)' '$(TARGET_CC)' '$(PKG_BUILD_DIR)' \
		> $(PKG_BUILD_DIR)/.cargo/config.toml
	cp $(CURDIR)/files/make-wrapper $(PKG_BUILD_DIR)/bin/make
	chmod +x $(PKG_BUILD_DIR)/bin/make
	$(HOME)/.cargo/bin/rustup target add $(RUST_TARGET) --toolchain stable
endef

define Build/Compile
	cd $(PKG_BUILD_DIR) && \
	env -u CFLAGS -u CXXFLAGS -u LDFLAGS \
	PATH=$(PKG_BUILD_DIR)/bin:$(PATH) \
	CC=$(TARGET_CC) AR=$(TARGET_AR) \
	CC_$(RUST_T_LOWER)=$(TARGET_CC) \
	AR_$(RUST_T_LOWER)=$(TARGET_AR) \
	CC_x86_64_unknown_linux_gnu=cc \
	AR_x86_64_unknown_linux_gnu=ar \
	$(HOME)/.cargo/bin/cargo +stable build --release \
		--target $(RUST_TARGET) \
		--bin hbbs --bin hbbr
endef

define Package/rustdesk-server/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/target/$(RUST_TARGET)/release/hbbs $(1)/usr/bin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/target/$(RUST_TARGET)/release/hbbr $(1)/usr/bin/
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) $(CURDIR)/files/rustdesk-server.init $(1)/etc/init.d/rustdesk-server
endef

$(eval $(call BuildPackage,rustdesk-server))
