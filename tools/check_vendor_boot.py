#!/usr/bin/env python3
"""校验 vendor_boot v4 镜像：打印头字段与 ramdisk 分片表。

用法: python3 check_vendor_boot.py <vendor_boot.img>
"""
import struct
import sys


def main(path):
    d = open(path, "rb").read()
    u = lambda o: struct.unpack_from("<I", d, o)[0]

    magic = d[:8].decode(errors="replace")
    version = u(8)
    page = u(12)
    vb_rd_size = u(24)
    header_size = u(2096)
    dtb_size = u(2100)
    num, ent = u(2116), u(2120)

    print("magic       = %s" % magic)
    print("version     = %d" % version)
    print("page        = %d" % page)
    print("vb_rd_size  = %d" % vb_rd_size)
    print("header_size = %d" % header_size)
    print("dtb_size    = %d" % dtb_size)
    print("fragments   = %d (entry_size %d)" % (num, ent))

    def align(x):
        return (x + page - 1) // page * page

    table_off = align(align(header_size) + vb_rd_size + align(dtb_size))
    kinds = {1: "PLATFORM", 2: "RECOVERY", 3: "DLKM"}
    for i in range(num):
        o = table_off + i * ent
        size, off, typ = u(o), u(o + 4), u(o + 8)
        name = d[o + 12:o + 44].rstrip(b"\0").decode(errors="replace")
        print("  entry[%d] type=%s size=%d off=%d name=%r"
              % (i, kinds.get(typ, str(typ)), size, off, name)))

    total = len(d)
    print("image_size  = %d (partition cap %d, spare %d)"
          % (total, 67108864, 67108864 - total))
    if magic != "VNDRBOOT":
        raise SystemExit("not a vendor_boot image")


if __name__ == "__main__":
    main(sys.argv[1])
