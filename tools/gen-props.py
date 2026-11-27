#!/usr/bin/env python3
#
# Copyright (C) 2026 nyxianglyph
#
# SPDX-License-Identifier: Apache-2.0
#
"""Carry the properties of a stock build.prop over into a device prop file.

The build regenerates vendor/build.prop and odm/etc/build.prop, so the stock
properties have to come from TARGET_{VENDOR,ODM}_PROP. Identity properties
the build writes itself are dropped. For repeated keys the last value wins,
as on the device; "?=" (optional) values only survive if nothing sets the
key for real. import lines are kept as they are. OVERRIDE lists the few
values an AOSP framework needs changed.

usage: gen-props.py <stock build.prop> <partition> [<stock build.prop> ...]
           > props/<partition>.prop
       The further stock build.prop files are only read for the 144 Hz
       SurfaceFlinger durations (see SF_144), which stock keeps in odm.
"""

import re
import sys

# Written by the build from the device tree / product configuration.
# ro.vndk.version must stay unset: with it linkerconfig puts the whole vendor
# in VNDK v34 mode, which breaks the vendor modules built from source here.
DROP = re.compile(r'|'.join([
    r'ro\.product\.(vendor|odm)\.[^.]+',
    r'ro\.(vendor|odm)\.build\..*',
    r'ro\.bootimage\.build\..*',
    r'ro\.board\.(platform|api_level|first_api_level)',
    r'ro\.product\.first_api_level',
    r'ro\.vndk\.version',
    r'ro\.vendor\.api_level',
]))

# HyperOS picks its SurfaceFlinger durations per refresh rate
# (debug.sf.144_fps.*, debug.sf.high_fps.*); AOSP only reads the base keys,
# which stock tunes for 60 Hz (sf 27.6 ms, app 20 ms). At 144 Hz that made
# SurfaceFlinger report 5 acquired buffers on the Xiaomi 14T, and
# BLASTBufferQueue then deadlocked in resizeFrameEventHistory(): no client
# ever drew. Every base key takes the value stock has for it at 144 Hz, in
# this build.prop or one of the others given.
SF_BASE = 'debug.sf.'
SF_144 = 'debug.sf.144_fps.'

# Values that have to differ from stock on an AOSP framework.
OVERRIDE = {
    # RenderEngine always runs on its own thread since Android 15, but with
    # the stock value "skiagl" it is still told that it does not, and then
    # skips its texture cache: every layer is imported as a new texture on
    # every composed frame (about 0.5 ms each), which does not fit the
    # 144 Hz frame time and makes window animations stutter.
    'debug.renderengine.backend': 'skiaglthreaded',
    # Stock turns cross-window blur on. On the Xiaomi 14T blur did not fit
    # the 144 Hz frame time; it stays off until it is measured on this phone.
    'ro.surface_flinger.supports_background_blur': '0',
}


def read_props(path):
    values, order, imports = {}, [], []
    for raw in open(path, encoding='utf-8', errors='replace'):
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        if line.startswith('import '):
            imports.append(line)
            continue
        optional = '?=' in line.split('=', 1)[0] + '='
        key, _, value = line.partition('?=' if optional else '=')
        key = key.strip()
        if DROP.fullmatch(key):
            continue
        if key not in values:
            order.append(key)
        if optional and key in values and not values[key][1]:
            continue
        values[key] = (value.strip(), optional)
    return values, order, imports


def main():
    values, order, imports = read_props(sys.argv[1])

    for path in [sys.argv[1]] + sys.argv[3:]:
        for key, (value, _) in read_props(path)[0].items():
            if key.startswith(SF_144) and SF_BASE + key[len(SF_144):] in values:
                values[SF_BASE + key[len(SF_144):]] = (value, False)
    for key, value in OVERRIDE.items():
        if key in values:
            values[key] = (value, False)

    print(f'# Carried over from the stock {sys.argv[2]} build.prop'
          ' by tools/gen-props.py')
    for line in imports:
        print(line)
    for key in order:
        value, optional = values[key]
        print(f'{key}{"?=" if optional else "="}{value}')


if __name__ == '__main__':
    main()
