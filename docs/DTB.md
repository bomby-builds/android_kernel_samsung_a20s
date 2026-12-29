# A20s DTB/dtbo notes

- Appended to Image.gz-dtb: `qcom/sda450` (qcom,msm-id 351 = 0x15f) and
  `qcom/sdm450` (338 = 0x152), neither with qcom,board-id.
  Config: CONFIG_BUILD_ARM64_APPENDED_DTB_IMAGE_NAMES="qcom/sda450 qcom/sdm450"
- Why: Samsung lk matches DTB by SoC type, then applies the stock dtbo
  overlay. Single SDM450 MTP DTB (board-id <8 3>) => lk no-match =>
  reboot to bootloader, kernel never starts (Heronix v0.2.1, 2026-12-29).
- dtbo partition: stock, 8 MiB, untouched (Alex dump, A207MUBS4CWF1,
  ili9881h overlays, SignerVer02 + AVBf intact).
- No separate dtb partition exists on A20s (recovery.fstab: dtbo only).
  DTBs travel appended to the kernel in boot.img; standalone .dtb files
  in patch zips are inspection copies, never flashed.
- Panel/board DTS from Samsung source (sdm450-pmi632-mtp-s3-S86117AA1)
  is ported into the tree by port.sh for reference/future dtbo work,
  but is NOT in the appended DTB list.
