#
# The Lua binding for ubus, with an asynchronous invoke.
#
# Why this exists as a package of its own rather than a patch to the base one:
# the stock libubus-lua only offers conn:call(), which runs ubus_invoke() and
# spins its own event loop until the answer arrives. In a daemon that already
# runs uloop — apman-status does, and answers RADIUS from the same loop — that
# blocks everything for as long as the peer takes. Measured on the fleet: a
# 'file exec sleep 5' sent by the controller froze the agent for five seconds,
# and with macaddr_acl=2 every station trying to associate in that window was
# turned away because nobody answered.
#
# It builds *only* lua/, out of the same ubus source at the same commit the base
# OpenWrt package pins. Nothing else that source can produce is built: no
# libubus, no ubusd, no cli. The module links against the libubus already in
# the staging tree — the one the base package built and the one that will be on
# the device — so there is never a second copy of the library and never a
# question which of them is in use.
#
# That is also why no ABI version is set here. -DABIVERSION only affects
# building libubus itself; we do not, and the SONAME our module records is
# whatever the base package produced. DEPENDS on +libubus carries the ABI
# pinning from there.
#
# The name is deliberately not libubus-lua: a second package under that name
# would be resolved by feed order, silently, and which one ends up in an image
# would depend on how the feeds were installed. This one PROVIDES it, so
# '+libubus-lua' dependencies still resolve, and CONFLICTS with it, because
# both write /usr/lib/lua/ubus.so.
#
# Updating it: match PKG_SOURCE_VERSION and PKG_SOURCE_DATE to the base ubus
# package of the OpenWrt release being built against, refresh the patch, and
# recompute PKG_MIRROR_HASH. Building against a source older or newer than the
# installed libubus is the one way to get this wrong quietly, so the commit is
# pinned to the base package's rather than to a branch.
#
# On the three patches: 100- is the asynchronous invoke and 110- hands out the
# file descriptor a request answered with, as an object that closes itself when
# collected (:read, :close, :getfd for uloop.fd_add), plus read_fd, close_fd and
# blob_decode, which Lua needs to do anything with one. Both are offered
# upstream together (github.com/openwrt/ubus#26, branch lua-async on
# ddimension/ubus); 110- sits on top of 100- and does not stand without it.
#
# 110- exists because 'log read' with stream:true answers with a descriptor
# rather than with data, and because a descriptor alone is useless here: there
# is no posix, no nixio and no lfs on these devices — checked on the fleet —
# and luasocket cannot wrap one either. blob_decode is in there because what
# comes down that descriptor is length prefixed blob attributes and not text.
#
# 090- stays ours on purpose. It puts cmake_minimum_required back into lua/CMakeLists.txt,
# and upstream removed it deliberately in b462895 as redundant — the top level
# inherits it, and configuring a subdirectory on its own is not something that
# project wants to support. Proposing it would be reverting a merged decision.
# We need it because this package configures lua/ alone, so we carry it here.
#
# This is free software, licensed under the GNU Lesser General Public License
# version 2.1, like the source it patches.

include $(TOPDIR)/rules.mk

PKG_NAME:=libubus-lua-async
PKG_VERSION:=2026.11.23~faa929a7
# PKG_RELEASE counts changes to our patch set on the same source commit; it
# goes back to 1 when PKG_VERSION moves. It must move when only the patches
# change: opkg/apk on a device sees the same version string otherwise and never
# installs the new one.
#
# Pinned to the ubus of openwrt.git main (snapshot). openwrt-25.12 still pins
# 24864e78 (2026-06-28): its build gets a module from a newer source than its
# libubus. Checked for faa929a7: lua/ compiles against the libubus.h of the
# source, which only gained a field at the end of struct ubus_context and new
# functions; the module holds the context by pointer only and calls none of
# them, so it loads against the older libubus. Still a mismatch, and the first
# place to look if ubus.so misbehaves on 25.12.
PKG_RELEASE:=2

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://git.openwrt.org/project/ubus.git
PKG_SOURCE_DATE:=2026-11-23
PKG_SOURCE_VERSION:=faa929a7e720815e972768ce1bb04c4e572a1332
PKG_MIRROR_HASH:=ae6c432899c2f66c150f9fb68b83f631807d280bccc8142ceab73ec925d34760

PKG_LICENSE:=LGPL-2.1
PKG_MAINTAINER:=Andre Valentin <avalentin@marcant.net>

CMAKE_INSTALL:=1
PKG_BUILD_FLAGS:=lto
PKG_ASLR_PIE_REGULAR:=1

# configure lua/ alone: it is a complete cmake project of its own, and pointing
# cmake at it skips the top level entirely
CMAKE_SOURCE_SUBDIR:=lua

include $(INCLUDE_DIR)/package.mk
include $(INCLUDE_DIR)/cmake.mk

define Package/libubus-lua-async
  SECTION:=libs
  CATEGORY:=Libraries
  TITLE:=Lua binding for the OpenWrt RPC client, with call_async
  URL:=https://git.openwrt.org/project/ubus.git
  DEPENDS:=+libubus +liblua
  PROVIDES:=libubus-lua
  CONFLICTS:=libubus-lua
endef

define Package/libubus-lua-async/description
The stock Lua binding plus conn:call_async(object, method, params, callback
[, timeout_seconds]): the request goes to the uloop the connection is already
attached to and the call returns at once. The callback runs exactly once with
(result_or_nil, status, fd_or_nil) — status is 0 on success and
UBUS_STATUS_TIMEOUT (7) when the deadline passed; fd is the descriptor a method
answered with, if any. Everything the stock binding does is unchanged.
endef

TARGET_CFLAGS += -I$(STAGING_DIR)/usr/include

# lua/CMakeLists.txt guards its target on BUILD_LUA, which the top level would
# normally have set
CMAKE_OPTIONS += \
	-DBUILD_LUA=ON \
	-DLUAPATH=/usr/lib/lua

define Package/libubus-lua-async/install
	$(INSTALL_DIR) $(1)/usr/lib/lua
	$(CP) $(PKG_INSTALL_DIR)/usr/lib/lua/ubus.so $(1)/usr/lib/lua/
endef

$(eval $(call BuildPackage,libubus-lua-async))
