#!/usr/bin/env python3
"""SMEM_ID_VENDOR2 NULL-deref fix for A20s.

Samsung lk does not populate SMEM_ID_VENDOR2. Upstream socinfo.c logs
"Failed to read SMEM_ID_VENDOR2" and then dereferences the NULL pointer
in smem_get_ddr_manufacturer_id -> socinfo_init panic at ~0.32s
(proven on hardware logs, Heronix v0.2.2, 2026-12-29). Fix: return early.
Idempotent; run inside the kernel tree root.
"""
import pathlib
import sys

p = pathlib.Path("drivers/soc/qcom/socinfo.c")
s = p.read_text()
old = 'pr_err("[B]%s(%d): Failed to read SMEM_ID_VENDOR2\\n", __func__, __LINE__);\n\t}'
new = 'pr_err("[B]%s(%d): Failed to read SMEM_ID_VENDOR2\\n", __func__, __LINE__);\n\t\treturn;\n\t}'
if new in s:
    print("SMEM fix already present")
elif old in s:
    p.write_text(s.replace(old, new))
    print("SMEM fix applied")
else:
    print("SMEM fix pattern not found - CHECK socinfo.c manually", file=sys.stderr)
    sys.exit(1)
