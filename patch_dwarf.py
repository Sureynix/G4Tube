#!/usr/bin/env python3
import glob
import struct
import sys


# Decodes ULEB128 (Unsigned Little-Endian Base 128). Little endian,
# so we left shift the incoming chunk; for big endian, you shift left the value beforehand.
# Each byte packs 7 data bits (0x7F mask = 0b01111111) + 1 continuation bit (0x80 = 0b10000000).
# Little-endian order: shift each 7-bit chunk left by 7 * index until MSB == 0.

def read_uleb_128(buf, off):
    val = shift = 0
    while True:
        b = buf[off]
        off += 1
        val |= (b & 0x7F) << shift
        if not (b & 0x80):
            return val, off
        shift += 7

def patch_object(path):
    with open(path, "rb") as f:
        data = bytearray(f.read())

    # Big-endian Mach-O 32-bit magic (MH_MAGIC)
    # Determines whether there's a Mach-O header here. 0xFEEDFACE is a special number.
    if len(data) < 28 or struct.unpack(">I", data[:4])[0] != 0xFEEDFACE:
        return False
    # Unpack first 28 bit layer (mach header)
    ncmds = struct.unpack(">I", data[16:20])[0]
    off = 28
    modified = False

    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack(">II", data[off : off + 8])
        if cmd == 1:  # Checks if unpacked LC_SEGMENT (layer 2) has commands
            nsects = struct.unpack(">I", data[off + 48 : off + 52])[0]
            soff = off + 56
            for _ in range(nsects): # Iterate through layer 3 (section)
                sectname = data[soff : soff + 16].split(b"\x00", 1)[0]
                segname = data[soff + 16 : soff + 32].split(b"\x00", 1)[0]
                if segname == b"__DWARF" and sectname == b"__debug_abbrev":
                    size, foff = struct.unpack(">II", data[soff + 36 : soff + 44])
                    p, end = foff, foff + size
                    while p < end: # Iterate through DWARF abbreviation table
                        code, p = read_uleb_128(data, p) # We care about THIS.
                        if code == 0:
                            continue
                        # Replace DW_TAG_unspecified_type (0x3b) with DW_TAG_base_type (0x24)
                        if data[p] == 0x3B:
                            data[p] = 0x24
                            modified = True
                        _, p = read_uleb_128(data, p)  # tag
                        p += 1  # See if there are children
                        while True:
                            # First two values can be 0x01 for children or 0x00 for none.
                            # After that, unlimited number of attributes and children possible
                            # 0x00 is also the STOP code for the children.
                            # This while loop goes to the next abbreviation code.
                            at, p = read_uleb_128(data, p)
                            fm, p = read_uleb_128(data, p)
                            if at == 0 and fm == 0:
                                break
                soff += 68
        off += cmdsize

    if modified:
        with open(path, "wb") as f:
            f.write(data)
    return modified

if __name__ == "__main__":
    build_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    patched = [p for p in glob.glob(f"{build_dir}/CMakeFiles/**/*.o", recursive=True) if patch_object(p)]
    print(f"Patched DW_TAG_unspecified_type in {len(patched)} object file(s).")
