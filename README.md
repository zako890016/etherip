# OpenWrt EtherIP Protocol Packages

OpenWrt の LuCI（「インターフェースを新規作成...」→「プロトコル」）に **EtherIP** を追加し、`netifd` から `etherip` コマンドを起動するためのパッケージ一式です。

## 対応コマンド

```sh
etherip [OPTIONS] { ipv4 | ipv6 } dst <ip addr> src <ip addr> tap <tap if name>
```

| LuCI / UCI オプション | コマンド引数 | 必須 | デフォルト |
| --- | --- | --- | --- |
| `ipversion` | `ipv4` / `ipv6` | はい | `ipv4` |
| `dst` | `dst <ip addr>` | はい | - |
| `src` | `src <ip addr>` | はい | - |
| `tap` | `tap <tap if name>` | いいえ | `etherip-<interface>` |
| `mtu` | `--mtu <mtu>`（先頭に付与） | いいえ | 未指定（`etherip` 側の既定 1500） |

> 補足: `netifd` の `proto_run_command` がプロセスをバックグラウンド管理・終了するため、スクリプト内では末尾の `&` は付けません。

## パッケージ構成

- `etherip-netifd/`
  - `Makefile`
  - `files/lib/netifd/proto/etherip.sh`
- `luci-proto-etherip/`
  - `Makefile`
  - `htdocs/luci-static/resources/protocol/etherip.js`

前提として、OpenWrt 側で `etherip` 実行バイナリが `PATH` 上（例: `/usr/bin/etherip` や `/usr/sbin/etherip`）にインストールされている必要があります。

## OpenWrt SDK / Buildroot でのビルド

1. `etherip-netifd` と `luci-proto-etherip` を OpenWrt buildroot または SDK の `package/` 配下にコピーします。
2. `make menuconfig` で以下を選択します。
   - `Network` -> `etherip-netifd`
   - `LuCI` -> `Protocols` -> `luci-proto-etherip`
3. パッケージをビルドします。
   ```sh
   make package/etherip-netifd/compile V=s
   make package/luci-proto-etherip/compile V=s
   ```

## 実機での簡易配置（開発確認用）

ビルドせずに動作確認する場合は、各ファイルを実機の同じパスへコピーします。

```sh
# etherip.sh -> /lib/netifd/proto/etherip.sh (chmod +x)
# etherip.js -> /www/luci-static/resources/protocol/etherip.js

chmod +x /lib/netifd/proto/etherip.sh
rm -rf /tmp/luci-indexcache* /tmp/luci-modulecache/
/etc/init.d/network reload
/etc/init.d/rpcd restart
```

## UCI 設定例 (`/etc/config/network`)

```uci
config interface 'eip0'
	option proto 'etherip'
	option ipversion 'ipv4'
	option dst '203.0.113.10'
	option src '192.0.2.10'
	option tap 'tap0'
	option mtu '1500'
```

## Contributors

- [Antigravity (Google DeepMind)](https://github.com/google-antigravity) — Initial package scaffolding (`etherip-netifd`, `luci-proto-etherip`, `README.md`)

