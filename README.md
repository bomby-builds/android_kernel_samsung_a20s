# android_kernel_samsung_a20s (Bomby)

Kernel tree for Samsung Galaxy A20s (SM-A207M, SDM450/MSM8953), maintained
by Bomby (bomby-muse) for the Infinity-X vendor/kernel build. Alex's tip
2026-12-29: "you'll have to make device and kernel tree" — this is the
kernel half; device tree lives in bomby-muse/a20s-builds under
`vendor-build/device/samsung/a20s/`.

## What this tree is (honest provenance)

Not written from scratch, and not Samsung's stock kernel:

- Base: Fairphone 3 kernel, LineageOS `lineage-22.2`, Linux **4.9.337**
  (github.com/LineageOS/android_kernel_fairphone_sdm632) — same SoC family,
  maintained, multilib-era HALs proven against it.
- Ported in from Samsung A20s kernel source
  (github.com/GalaxyA20s/android_kernel_samsung_a20s): Ilitek ili9881h/
  ili9882n + FocalTech touch, Egis/FPC/ChipOne fingerprint, Samsung
  panel/board DTS. See `scripts/port.sh`.
- SMEM fix: `drivers/soc/qcom/socinfo.c` — Samsung lk does not populate
  SMEM_ID_VENDOR2; stock code logs then NULL-derefs (proven panic
  2026-12-29, Heronix v0.2.2). Fix returns early. `scripts/apply-smem-fix.py`.
- **Stock clocks only** (Alex cancelled overclocking as too risky).
- Modules are built in the same compilation as the kernel — vendor modules
  must match vermagic/MODVERSIONS CRCs or they refuse to load (Alex's rule).

## Branches

- `main` — this bootstrap package only (scripts/workflows/docs). Small.
- `a20s-infinityx-4.9` — the actual full kernel source tree, created by
  running the **bootstrap-kernel-tree** workflow once (it clones FP3 +
  Samsung, applies port + SMEM fix + defconfig, and pushes the result as
  that branch using the repo's own GITHUB_TOKEN). Nobody pushes a full
  kernel tree from a slow VM by hand.
- Device tree expects this repo cloned at `kernel/samsung/a20s` in the
  ROM tree, config `a20s_infinityx_defconfig` (generated at bootstrap
  from `lineageos_FP3_defconfig` + `arch/arm64/configs/a20s.fragment`;
  the fragment is the reviewable part, the full defconfig is generated).

## DTB rule (do not break)

Appended DTBs must be the **pair** `qcom/sda450` (msm-id 0x15f) +
`qcom/sdm450` (msm-id 0x152), **no qcom,board-id**. Samsung lk picks by
SoC type and applies the stock dtbo overlay (ili9881h panel). A single
MTP DTB with board-id <8 3> is rejected by lk — kernel never starts
(proven 2026-12-29). Stock dtbo partition stays untouched; there is no
separate dtb partition on A20s. Details: `docs/DTB.md`.

## Build

Actions → **build-kernel** (workflow_dispatch), or locally:

    export ARCH=arm64 SUBARCH=arm64
    make O=out a20s_infinityx_defconfig LLVM=1 \
      CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu-
    make O=out -j$(nproc) LLVM=1 CLANG_TRIPLE=aarch64-linux-gnu- \
      CROSS_COMPILE=aarch64-linux-gnu- KCFLAGS=-integrated-as \
      DTC_EXT=/usr/bin/dtc Image.gz-dtb modules

Boot image packaging (Samsung SEANDROIDENFORCE + SignerVer02 + AVBf
trailer, 64 MiB) is done by the vendor/boot packaging step, not here.

## Known gaps

- AW87329 speaker amp driver missing (speaker likely dead).
- SMB1355/serial/Type-C config gaps noted in static audit 2026-12-29.
- UNTESTED as a repo build until run #1 of build-kernel + Alex flashes it.

GPL-2.0, same as upstream kernel sources.
