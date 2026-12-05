include $(TOPDIR)/rules.mk

PKG_NAME:=rustdesk-server
PKG_VERSION:=1.1.9
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/rustdesk/rustdesk-server.git
PKG_SOURCE_VERSION:=$(PKG_VERSION)
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=AGPL-3.0
PKG_LICENSE_FILES:=LICENSE
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)
PKG_BUILD_DEPENDS:=golang/host

include $(INCLUDE_DIR)/package.mk

define Package/rustdesk-server
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Remote Access
  TITLE:=RustDesk Server (hbbs + hbbr)
  DEPENDS:=@x86_64
  URL:=https://github.com/rustdesk/rustdesk-server
  DEPENDS:=+libpthread
  PKGARCH:=$(ARCH)
endef

define Package/rustdesk-server/description
  Self-hosted RustDesk server: hbbs (ID/Rendezvous) + hbbr (Relay).
endef

define Build/Prepare
	$(call Build/Prepare/Default)
	printf '%s\n' '#include <fcntl.h>' '#include <stdio.h>' '#include <unistd.h>' 'int open64(const char*p,int f,mode_t m){return open(p,f,m);}' 'FILE*fopen64(const char*p,const char*m){return fopen(p,m);}' 'off_t lseek64(int fd,off_t o,int w){return lseek(fd,o,w);}' > $(PKG_BUILD_DIR)/alias.c
	$(TARGET_CC) -c $(PKG_BUILD_DIR)/alias.c -o $(PKG_BUILD_DIR)/alias.o
	mkdir -p $(PKG_BUILD_DIR)/bin
	cp $(CURDIR)/files/make-wrapper $(PKG_BUILD_DIR)/bin/make
	chmod +x $(PKG_BUILD_DIR)/bin/make
	ln -sf $(TARGET_CC) $(HOME)/.cargo/bin/musl-gcc
	ln -sf $(TARGET_AR) $(HOME)/.cargo/bin/musl-ar
	$(HOME)/.cargo/bin/rustup target add x86_64-unknown-linux-musl --toolchain stable 2>/dev/null || true
	cd $(PKG_BUILD_DIR) && \
	PATH=$(PKG_BUILD_DIR)/bin:$(HOME)/.cargo/bin:$$$$PATH \
	CC=$(TARGET_CC) AR=$(TARGET_AR) \
	CC_x86_64_unknown_linux_musl=$(TARGET_CC) \
	AR_x86_64_unknown_linux_musl=$(TARGET_AR) \
	CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER=$(TARGET_CC) \
	RUSTFLAGS="-C target-feature=-crt-static -C linker=$(TARGET_CC) -C link-arg=-lm -C link-arg=-lpthread -C link-arg=-lstdc++ -C link-arg=$(PKG_BUILD_DIR)/alias.o" \
	$(HOME)/.cargo/bin/cargo build --release \
		--target x86_64-unknown-linux-musl \
		--bin hbbs --bin hbbr
endef

define Build/Compile
	true
endef

define Package/rustdesk-server/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/target/x86_64-unknown-linux-musl/release/hbbs $(1)/usr/bin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/target/x86_64-unknown-linux-musl/release/hbbr $(1)/usr/bin/
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) $(CURDIR)/files/rustdesk-server.init $(1)/etc/init.d/rustdesk-server
endef

$(eval $(call BuildPackage,rustdesk-server))
