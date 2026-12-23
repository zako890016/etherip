#!/bin/sh

[ -n "$INCLUDE_ONLY" ] || {
	. /lib/functions.sh
	. ../netifd-proto.sh
	init_proto "$@"
}

proto_etherip_init_config() {
	no_device=1
	available=1

	proto_config_add_string "ipversion"
	proto_config_add_string "dst"
	proto_config_add_string "src"
	proto_config_add_string "tap"
	proto_config_add_int "mtu"
}

proto_etherip_setup() {
	local config="$1"
	local etherip_bin ipversion dst src tap mtu

	etherip_bin="$(command -v etherip)"
	if [ -z "$etherip_bin" ]; then
		proto_notify_error "$config" "MISSING_BINARY"
		proto_block_restart "$config"
		return 1
	fi

	json_get_vars ipversion dst src tap mtu

	[ -z "$ipversion" ] && ipversion="ipv4"
	[ -z "$tap" ] && tap="etherip-${config}"

	case "$ipversion" in
		ipv4|ipv6)
			;;
		*)
			proto_notify_error "$config" "INVALID_IPVERSION"
			proto_block_restart "$config"
			return 1
			;;
	esac

	if [ -z "$dst" ]; then
		proto_notify_error "$config" "MISSING_DST"
		proto_block_restart "$config"
		return 1
	fi

	if [ -z "$src" ]; then
		proto_notify_error "$config" "MISSING_SRC"
		proto_block_restart "$config"
		return 1
	fi

	# Build: etherip [--mtu <mtu>] { ipv4 | ipv6 } dst <ip addr|hostname> src <ip addr> tap <tap if name>
	if [ -n "$mtu" ]; then
		proto_run_command "$config" "$etherip_bin" \
			--mtu "$mtu" \
			"$ipversion" \
			dst "$dst" \
			src "$src" \
			tap "$tap"
	else
		proto_run_command "$config" "$etherip_bin" \
			"$ipversion" \
			dst "$dst" \
			src "$src" \
			tap "$tap"
	fi

	local i=0
	while [ "$i" -lt 5 ]; do
		[ -d "/sys/class/net/${tap}" ] && break
		sleep 1
		i=$((i + 1))
	done

	if [ ! -d "/sys/class/net/${tap}" ]; then
		proto_notify_error "$config" "TAP_CREATE_FAILED"
		proto_kill_command "$config"
		return 1
	fi

	proto_init_update "$tap" 1
	proto_send_update "$config"
}

proto_etherip_teardown() {
	local config="$1"
	proto_kill_command "$config"
}

[ -n "$INCLUDE_ONLY" ] || {
	add_protocol etherip
}
