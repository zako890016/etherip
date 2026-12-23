# Copyright (C) 2026
#
# This is free software, licensed under the MIT License.

include $(TOPDIR)/rules.mk

PKG_NAME:=etherip-netifd
PKG_VERSION:=1.0.0
PKG_RELEASE:=1

PKG_LICENSE:=MIT
PKG_BUILD_PARALLEL:=1

include $(INCLUDE_DIR)/package.mk

define Package/etherip-netifd
  SECTION:=net
  CATEGORY:=Network
  TITLE:=netifd protocol support for EtherIP
  DEPENDS:=+kmod-tun
  PKGARCH:=all
endef

define Package/etherip-netifd/description
  Provides a netifd protocol handler (/lib/netifd/proto/etherip.sh) that
  launches the etherip userspace command for UCI network interfaces with
  proto 'etherip'.
endef

define Build/Compile
endef

define Package/etherip-netifd/install
	$(INSTALL_DIR) $(1)/lib/netifd/proto
	$(INSTALL_BIN) ./files/lib/netifd/proto/etherip.sh $(1)/lib/netifd/proto/etherip.sh
endef

$(eval $(call BuildPackage,etherip-netifd))
