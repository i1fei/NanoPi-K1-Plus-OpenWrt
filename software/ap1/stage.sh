#!/bin/bash
set -euo pipefail
src=$1
root=$(pwd)
work=$root/.work/app-inputs
mkdir -p "$work" "$src/files" "$src/package/k1apps"
fetch(){ git init -q "$work/$1"; git -C "$work/$1" fetch --depth=1 "https://github.com/$2.git" "$3"; git -C "$work/$1" checkout -q --detach FETCH_HEAD; test "$(git -C "$work/$1" rev-parse HEAD)" = "$3"; }
fetch push gaoyaxuan/luci-app-pushbot 12354828b004ac5981298f1a827a4b4652308df9
fetch mos sbwml/luci-app-mosdns a8a6caffe04167dbb17407a63463eb4ce7243873
cp -a "$work/push/luci-app-pushbot" "$work/mos/luci-app-mosdns" "$work/mos/geo2txt" "$src/package/k1apps/"
cp -a software/ap1/files/. "$src/files/"
D=$src/files/usr/lib/k1-ap
chmod 755 "$D/start" "$src/files/etc/init.d/k1-ap"
mkdir -p "$src/files/etc/rc.d" "$src/files/etc/openclash/core"
ln -s ../init.d/k1-ap "$src/files/etc/rc.d/S99k1-ap"
curl -fLsS --retry 3 https://github.com/i1fei/NanoPi-K1-Plus-OpenWrt/releases/download/ac42010-ap1/ac42010-ap1-rebuild.zip -o "$work/ap.zip"
echo "e27caf417a67a36912b9ae473484141f3c07ea43ace723efb21e2d0134c4dd7a  $work/ap.zip" | sha256sum -c -
for f in compat.ko cfg80211.ko rtl8189es.ko wpad; do unzip -p "$work/ap.zip" "payload/$f" > "$D/$f"; done
chmod 755 "$D/wpad"; ln -s wpad "$D/hostapd"
curl -fLsS --retry 3 https://github.com/MetaCubeX/mihomo/releases/download/v1.19.35/mihomo-linux-arm64-v1.19.35.gz -o "$work/core.gz"
echo "c905e5b269be631c0b0335ea23e26693d168f01ffc6bedcd818f6e7fa86fcf94  $work/core.gz" | sha256sum -c -
gzip -dc "$work/core.gz" > "$src/files/etc/openclash/core/clash_meta"; chmod 755 "$src/files/etc/openclash/core/clash_meta"
