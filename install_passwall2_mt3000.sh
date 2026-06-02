#!/bin/sh

set -e

PW_VER="26.5.19-1"
PW_APP="luci-app-passwall2_26.5.19-r1_all.ipk"
PW_RU="luci-i18n-passwall2-ru_26.5.19_all.ipk"
DIR="/tmp/passwall2"

echo "=========================================="
echo " PassWall2 installer for OpenWrt 23.05"
echo " MT3000 (aarch64_cortex-a53)"
echo "=========================================="

if opkg list-installed | grep -q "^luci-app-passwall2 "; then
    echo ""
    echo "=========================================="
    echo " PassWall2 уже установлен"
    echo " У тебя уже есть рабочий PassWall2"
    echo " Обновление не требуется"
    echo "=========================================="
    exit 0
fi

if ! opkg print-architecture | grep -q "aarch64_cortex-a53"; then
    echo ""
    echo "=========================================="
    echo " Ошибка: неподдерживаемая архитектура"
    echo " Требуется: aarch64_cortex-a53"
    echo "=========================================="
    opkg print-architecture
    exit 1
fi

mkdir -p "$DIR"
cd "$DIR"

echo ""
echo "Обновление списков пакетов..."
opkg update

echo ""
echo "Установка зависимостей..."

opkg install \
    coreutils \
    coreutils-base64 \
    coreutils-nohup \
    curl \
    ip-full \
    libuci-lua \
    lua \
    luci-compat \
    luci-lib-jsonc \
    lyaml \
    resolveip \
    luci-lua-runtime \
    tcping \
    geoview \
    v2ray-geoip \
    v2ray-geosite \
    xray-core

echo ""
echo "Скачивание PassWall2..."

rm -f *.ipk

wget "https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/download/${PW_VER}/${PW_APP}"
wget "https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/download/${PW_VER}/${PW_RU}"

echo ""
echo "Установка PassWall2..."

opkg install "$PW_APP"
opkg install "$PW_RU"

echo ""
echo "Перезапуск LuCI..."

/etc/init.d/rpcd restart
/etc/init.d/uhttpd restart

echo ""
echo "Проверка установленных пакетов..."

opkg list-installed | grep -E "passwall|xray|sing|geo|tcping|geoview"

echo ""
echo "=========================================="
echo " Установка завершена"
echo " PassWall2 успешно установлен"
echo " Открой: Службы -> PassWall2"
echo "=========================================="

exit 0
