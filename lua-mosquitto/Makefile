include $(TOPDIR)/rules.mk

PKG_NAME:=lua-mosquitto
PKG_VERSION:=0.4.1.9.1
PKG_RELEASE:=3
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=André Valentin <avalentin@marcant.net>

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/flukso/lua-mosquitto.git
PKG_SOURCE_VERSION:=ad59ad6f2d7fd1f785e260aaa5863e64692f6e71
PKG_SOURCE_SUBDIR:=$(PKG_NAME)-$(PKG_VERSION)
# The source version belongs in the tarball name: without it a version bump
# that keeps PKG_VERSION would reuse the stale tarball sitting in dl/.
PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION)-$(PKG_SOURCE_VERSION).tar.gz
PKG_MIRROR_HASH:=6b5af8b79e9057dc7f7d50cdfca0e1d6e7d8713e8fe4256fbe7271ca9a71baf2

# LTO off: on mips_24kc/mipsel the LTO codegen re-emits non-PIC relocations
# for the symbols this module deliberately leaves undefined at link time
# (classic Lua C-module pattern — no -llua on the link line), and ld.bfd
# rejects them in a shared object (R_MIPS_26/R_MIPS16_26).
PKG_BUILD_FLAGS:=gc-sections

include $(INCLUDE_DIR)/package.mk

define Package/lua-mosquitto
	SUBMENU:=Lua
	SECTION:=lang
	CATEGORY:=Languages
	TITLE:=lua-mosquitto
	URL:=https://github.com/flukso/lua-mosquitto
	DEPENDS:=+lua +libmosquitto-ssl
endef

define Package/lua-mosquitto/description
	Mosquitto based MQTT ( http://mqtt.org/ ) client library for Lua. MQTT is a popular network communication protocol working by "publish/subscribe" model.
endef

define Package/lua-mosquitto/install
	$(INSTALL_DIR) $(1)/usr/lib/lua
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/mosquitto.so $(1)/usr/lib/lua/mosquitto.so
endef

$(eval $(call BuildPackage,lua-mosquitto))
