#!/bin/bash
# Run inside FP3 kernel tree; $1 = Samsung A20s kernel tree
# (bomby-muse/android_kernel_samsung_a20s bootstrap; see README.md)
set -eux
S="$1"
# Touch: Ilitek ili9881h/ili9882n + FocalTech n9 (ft8006p)
for d in ili9881h ili9882n focaltech_touch_n9; do
  rm -rf "drivers/input/touchscreen/$d"
  cp -r "$S/drivers/input/touchscreen/$d" "drivers/input/touchscreen/$d"
done
# Samsung focaltech_touch replaces FP3's (ft8006p support)
rm -rf drivers/input/touchscreen/focaltech_touch
cp -r "$S/drivers/input/touchscreen/focaltech_touch" drivers/input/touchscreen/focaltech_touch
for d in ili9881h ili9882n focaltech_touch_n9; do
  grep -q "touchscreen/$d/Kconfig" drivers/input/touchscreen/Kconfig || \
    echo "source \"drivers/input/touchscreen/$d/Kconfig\"" >> drivers/input/touchscreen/Kconfig
done
grep -E 'ili9881h|ili9882n|focaltech_touch_n9' "$S/drivers/input/touchscreen/Makefile" >> drivers/input/touchscreen/Makefile || true
# Fingerprint: egis/fpc/chipone
for d in egis fpc chipone; do
  rm -rf "drivers/input/fingerprint/$d"
  cp -r "$S/drivers/input/fingerprint/$d" "drivers/input/fingerprint/$d"
done
cp "$S/drivers/input/fingerprint/Kconfig" drivers/input/fingerprint/Kconfig.samsung
grep -q 'fingerprint/Kconfig' drivers/input/Kconfig || \
  echo 'source "drivers/input/fingerprint/Kconfig.samsung"' >> drivers/input/Kconfig
cat "$S/drivers/input/fingerprint/Makefile" >> drivers/input/fingerprint/Makefile
# Panel/board DTS (Samsung A20s sdm450)
cp "$S"/arch/arm64/boot/dts/qcom/*.dts "$S"/arch/arm64/boot/dts/qcom/*.dtsi arch/arm64/boot/dts/qcom/ 2>/dev/null || true
grep -q S86117AA1 arch/arm64/boot/dts/qcom/Makefile || \
  echo 'dtb-$(CONFIG_ARCH_SDM450) += sdm450-pmi632-mtp-s3-S86117AA1.dtb' >> arch/arm64/boot/dts/qcom/Makefile
# Config fragment from Samsung defconfig (touch/fingerprint/panel-relevant)
grep -E 'CONFIG_(TOUCHSCREEN_(ILI|FTS|FOCAL)|FINGERPRINT|EGIS|FPC|CHIPONE|SEC_|INPUT_FINGERPRINT)' \
  "$S/arch/arm64/configs/a20s_eur_open_defconfig" > /tmp/a20s-fragment.config || true
cat /tmp/a20s-fragment.config
echo "port.sh done"
