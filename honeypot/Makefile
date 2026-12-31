#
# This is free software, licensed under the GNU General Public License v2.
# See /LICENSE for more information.
#

include $(TOPDIR)/rules.mk

PKG_NAME:=honeypot
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/ddimension/honeypot-autoban.git
PKG_SOURCE_DATE:=2026-12-31
PKG_SOURCE_VERSION:=ade8523939ac4056304487a12f6238dd84bbd999
PKG_MIRROR_HASH:=aafff4e4c769088d12bb147e20ac84cdaffa9702a2602e6c7c2837ffab168ce6

PKG_LICENSE:=GPL-2.0-only
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=Andre Valentin <avalentin@marcant.net>

include $(INCLUDE_DIR)/package.mk

define Package/hp-sensor
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Honeypot sensor (decoy TCP ports)
  DEPENDS:=+libcurl
  USERID:=hp-sensor:hp-sensor
endef

define Package/hp-sensor/description
  Listens on decoy TCP ports, closes every connection at once and reports its
  source to a central ban service (hp-band). Disabled until it is configured.
endef

define Package/hp-sensor/conffiles
/etc/config/hp-sensor
endef

# Shell only: the dependencies are runtime-only (EXTRA_DEPENDS), otherwise
# firewall4 would drag the kernel module tree into every build.
# EXTRA_DEPENDS needs commas and a version for each entry.
define Package/hp-enforcer
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Firewall
  TITLE:=Apply a honeypot ban list to nftables
  EXTRA_DEPENDS:=firewall4 (>=2022), curl (>=7.85)
  PKGARCH:=all
endef

define Package/hp-enforcer/description
  Polls the ban list of a central honeypot ban service (hp-band) and drops
  the listed sources in an nftables table of its own, before conntrack and
  independent of firewall4. Disabled until it is configured.
endef

define Package/hp-enforcer/conffiles
/etc/config/hp-enforcer
endef

define Build/Configure
	cd $(PKG_BUILD_DIR) && ./configure --prefix=/usr --with-init=openwrt \
		CC="$(TARGET_CC)" CPPFLAGS="$(TARGET_CPPFLAGS)" \
		CFLAGS="$(TARGET_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" \
		CURL_LIBS=-lcurl
endef

define Build/Compile
	$(MAKE) -C $(PKG_BUILD_DIR) DESTDIR="$(PKG_INSTALL_DIR)" install
endef

define Package/hp-sensor/install
	$(INSTALL_DIR) $(1)/etc/config $(1)/etc/init.d $(1)/etc/capabilities \
		$(1)/etc/hotplug.d/iface $(1)/usr/sbin
	$(INSTALL_CONF) $(PKG_INSTALL_DIR)/etc/config/hp-sensor $(1)/etc/config/
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/etc/init.d/hp-sensor $(1)/etc/init.d/
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/etc/hotplug.d/iface/90-hp-sensor $(1)/etc/hotplug.d/iface/
	$(INSTALL_DATA) $(PKG_INSTALL_DIR)/etc/capabilities/hp-sensor.json $(1)/etc/capabilities/
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/sbin/hp-sensor $(1)/usr/sbin/
endef

define Package/hp-enforcer/install
	$(INSTALL_DIR) $(1)/etc/config $(1)/etc/init.d $(1)/usr/sbin
	$(INSTALL_CONF) $(PKG_INSTALL_DIR)/etc/config/hp-enforcer $(1)/etc/config/
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/etc/init.d/hp-enforcer $(1)/etc/init.d/
	$(INSTALL_BIN) $(PKG_INSTALL_DIR)/usr/sbin/hp-enforcer $(1)/usr/sbin/
endef

$(eval $(call BuildPackage,hp-sensor))
$(eval $(call BuildPackage,hp-enforcer))
