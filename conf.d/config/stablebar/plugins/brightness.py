#!/usr/bin/env python3
"""Built-in display brightness via macOS's private DisplayServices framework.

  brightness.py            print StableBar widget JSON (glyph + percent)
  brightness.py +0.05      change brightness by a fraction (negative to dim)
"""
import ctypes, json, sys

cg = ctypes.CDLL("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
ds = ctypes.CDLL("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices")
ds.DisplayServicesGetBrightness.argtypes = [ctypes.c_uint32, ctypes.POINTER(ctypes.c_float)]
ds.DisplayServicesSetBrightness.argtypes = [ctypes.c_uint32, ctypes.c_float]
cg.CGDisplayIsBuiltin.argtypes = [ctypes.c_uint32]


def builtin_display():
    ids = (ctypes.c_uint32 * 16)()
    count = ctypes.c_uint32()
    cg.CGGetOnlineDisplayList(16, ids, ctypes.byref(count))
    return next((d for d in ids[: count.value] if cg.CGDisplayIsBuiltin(d)), None)


def get(display):
    b = ctypes.c_float()
    return b.value if ds.DisplayServicesGetBrightness(display, ctypes.byref(b)) == 0 else None


display = builtin_display()
level = get(display) if display is not None else None
if level is None:  # lid closed / no built-in display: take no space on the bar
    print(json.dumps({"text": "", "hidden": True}))
    sys.exit(0)

if len(sys.argv) > 1:
    level = min(1.0, max(0.0, level + float(sys.argv[1])))
    ds.DisplayServicesSetBrightness(display, level)
    sys.exit(0)

pct = round(level * 100)
print(json.dumps({"text": f"{pct}%", "fields": {"percent": str(pct)}, "values": {"brightness": level}}))
