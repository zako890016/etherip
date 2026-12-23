'use strict';
'require form';
'require network';
'require uci';

return network.registerProtocol('etherip', {
	getI18n: function() {
		return _('EtherIP');
	},

	getIfname: function() {
		return this._ubus('l3_device') ||
			this._ubus('device') ||
			uci.get('network', this.sid, 'tap') ||
			'etherip-%s'.format(this.sid);
	},

	getPackageName: function() {
		return 'etherip-netifd';
	},

	isFloating: function() {
		return true;
	},

	isVirtual: function() {
		return true;
	},

	getDevices: function() {
		return null;
	},

	containsDevice: function(ifname) {
		return (network.getIfnameOf(ifname) == this.getIfname());
	},

	renderFormOptions: function(s) {
		var o;

		o = s.taboption('general', form.ListValue, 'ipversion', _('IP version'));
		o.value('ipv4', _('IPv4'));
		o.value('ipv6', _('IPv6'));
		o.default = 'ipv4';
		o.rmempty = false;

		o = s.taboption('general', form.Value, 'dst', _('宛先のIPアドレスかホスト名'),
			_('Remote endpoint IP address or hostname (dst &lt;ip addr|hostname&gt;).'));
		o.datatype = 'host';
		o.rmempty = false;

		o = s.taboption('general', form.Value, 'src', _('Source IP address'),
			_('Local endpoint IP address (src &lt;ip addr&gt;).'));
		o.datatype = 'ipaddr';
		o.rmempty = false;

		o = s.taboption('general', form.Value, 'tap', _('TAP interface name'),
			_('Name of the TAP interface created by etherip (tap &lt;tap if name&gt;). Defaults to etherip-%s.').format(s.section));
		o.placeholder = 'etherip-%s'.format(s.section);
		o.rmempty = true;
		o.validate = function(section_id, value) {
			if (!value)
				return true;
			if (value.length > 15)
				return _('Interface name must be 15 characters or fewer.');
			if (!/^[a-zA-Z0-9._-]+$/.test(value))
				return _('Interface name contains invalid characters.');
			return true;
		};

		o = s.taboption('general', form.Value, 'mtu', _('MTU'),
			_('Packet MTU passed as --mtu &lt;mtu&gt; (Not a tunnel IF mtu). Default: 1500.'));
		o.datatype = 'range(576, 9200)';
		o.placeholder = '1500';
		o.rmempty = true;
	}
});
