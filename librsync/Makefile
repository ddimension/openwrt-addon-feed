#
# Copyright (C) 2006-2010 OpenWrt.org
#
# This is free software, licensed under the GNU General Public License v2.
# See /LICENSE for more information.
#

include $(TOPDIR)/rules.mk

PKG_NAME:=librsync
PKG_VERSION:=2.3.4
PKG_RELEASE:=2
PKG_MAINTAINER:=André Valentin <avalentin@marcant.net>
PKG_LICENSE:=LGPL-2.1-or-later
PKG_LICENSE_FILES:=COPYING

PKG_SOURCE_URL:=https://github.com/librsync/librsync.git
PKG_SOURCE_PROTO:=git
PKG_SOURCE_VERSION:=v2.3.4
PKG_MIRROR_HASH:=2185a0dce722276fcdda9cfe82897cfced17232f10f913af7a5ca913e0d43ced
PKG_CHECK_FORMAT_SECURITY:=0
PKG_USE_NINJA:=0
PKG_FIXUP:=autoreconf
CMAKE_INSTALL:=1
PKG_INSTALL:=1

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

#TARGET_CFLAGS += $(FPIC)
CMAKE_OPTIONS = -DCMAKE_BUILD_TYPE=Release 

define Package/librsync
  SECTION:=libs
  CATEGORY:=Libraries
  TITLE:=implementation of the rolling-checksum algorithm
  DEPENDS:=+libbz2 +libpopt +zlib
  URL:=https://github.com/librsync/librsync
endef

define Package/librsync/description
	librsync implements the rolling-checksum algorithm of remote file
	synchronization that was popularized by the rsync utility and is
	used in rproxy. This algorithm transfers the differences between 2
	files without needing both files on the same system.
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/usr/include
	$(CP) $(PKG_INSTALL_DIR)/usr/include/librsync.h $(1)/usr/include/
	$(CP) $(PKG_INSTALL_DIR)/usr/include/librsync_export.h $(1)/usr/include/
	$(INSTALL_DIR) $(1)/usr/lib
	$(CP) $(PKG_INSTALL_DIR)/usr/lib/librsync.so* $(1)/usr/lib/
endef

define Package/librsync/install
	$(INSTALL_DIR) $(1)/usr/lib
	$(CP) $(PKG_INSTALL_DIR)/usr/lib/librsync.so.* $(1)/usr/lib/
endef

$(eval $(call BuildPackage,librsync))
