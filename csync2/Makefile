#
# Copyright (C) 2006-2013 OpenWrt.org
# Taken over from VPN-to-go Release_2026.01 (marcant-extras), bumped to upstream master 2026-05-26
#
# This is free software, licensed under the GNU General Public License v2.
# See /LICENSE for more information.
#

include $(TOPDIR)/rules.mk

PKG_NAME:=csync2
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/LINBIT/csync2.git
PKG_SOURCE_DATE:=2026-05-26
PKG_SOURCE_VERSION:=253bfc485f7ffc4efe7c7e5d1ec34554ddc9c897
PKG_MIRROR_HASH:=1fc537dfa75ce7b11767f0e302549904df7eb3c32ddb6e3c558e95ca08da7e2e

PKG_MAINTAINER:=André Valentin <avalentin@marcant.net>
PKG_LICENSE:=GPL-2.0-or-later
PKG_LICENSE_FILES:=COPYING

include $(INCLUDE_DIR)/package.mk

PKG_FIXUP:=autoreconf


define Package/csync2
  SECTION:=net
  CATEGORY:=Network
  DEPENDS:=+libgnutls +librsync +libsqlite3
  TITLE:=csync2 synchronization tool
endef

define Package/csync2/description
  csync2 synchronization tool
endef

define Package/csync2/conffiles
/etc/csync2/*
/etc/csync2/database/*.db
endef


TARGET_CFLAGS += -ffunction-sections $(FPIC) -DWITH_SSL

CONFIGURE_ARGS+= \
	--disable-mysql \
	--disable-postgres \
	--sysconfdir=/etc/csync2

define Build/Configure
	(cd $(PKG_BUILD_DIR); aclocal;autoheader;automake --add-missing --copy;autoconf)
	$(call Build/Configure/Default,,$(SITE_VARS))
endef


define Build/Compile
	$(call Build/Compile/Default)
	make -C $(PKG_BUILD_DIR) \
		DESTDIR="$(PKG_INSTALL_DIR)" MANDIR="/man" LIBDIR=/lib \
		install
endef

define Package/csync2/install
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./files/csync2.config $(1)/etc/config/csync2
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/csync2.init $(1)/etc/init.d/csync2
	$(INSTALL_DIR) $(1)/etc/csync2
	$(INSTALL_DIR) $(1)/etc/csync2/database
	$(INSTALL_CONF) $(PKG_INSTALL_DIR)/etc/csync2/csync2.cfg $(1)/etc/csync2/csync2.cfg
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/sbin/csync2-compare $(1)/usr/sbin/csync2-compare
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/sbin/csync2 $(1)/usr/sbin/csync2
endef

$(eval $(call BuildPackage,csync2))
