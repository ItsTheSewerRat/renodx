"""Rebuild the checked-in DXBC patches from an original Endfield 1.6 dump.

Usage: python patch_bytecode.py DUMP_DIRECTORY OUTPUT_DIRECTORY
Requires Windows and the repository's bin/cmd_Decompiler.exe assembler.
No shader is decompiled to HLSL or recompiled through FXC.
"""

import ctypes
import difflib
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys


def disassemble(data):
    compiler = ctypes.WinDLL("d3dcompiler_47.dll")
    compiler.D3DDisassemble.argtypes = [
        ctypes.c_void_p, ctypes.c_size_t, ctypes.c_uint,
        ctypes.c_char_p, ctypes.POINTER(ctypes.c_void_p),
    ]
    compiler.D3DDisassemble.restype = ctypes.c_long
    blob = ctypes.c_void_p()
    result = compiler.D3DDisassemble(data, len(data), 128, None, ctypes.byref(blob))
    if result < 0:
        raise RuntimeError(f"D3DDisassemble failed: {result & 0xFFFFFFFF:08X}")
    table = ctypes.cast(blob, ctypes.POINTER(ctypes.POINTER(ctypes.c_void_p))).contents
    pointer = ctypes.WINFUNCTYPE(ctypes.c_void_p, ctypes.c_void_p)(table[3])(blob)
    text = ctypes.string_at(pointer).decode()
    ctypes.WINFUNCTYPE(ctypes.c_ulong, ctypes.c_void_p)(table[2])(blob)
    return [line.strip() for line in text.splitlines()
            if line.strip() and not line.lstrip().startswith("//")]


def signatures(data):
    result = {}
    count = struct.unpack_from("<I", data, 28)[0]
    for offset in struct.unpack_from(f"<{count}I", data, 32):
        tag, length = struct.unpack_from("<4sI", data, offset)
        if tag in (b"ISGN", b"ISG1", b"OSGN", b"OSG1", b"PCSG", b"PSG1"):
            result[tag] = data[offset + 8:offset + 8 + length]
    return result


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    source = Path(__file__).resolve().parent
    dump, output = map(Path, sys.argv[1:])
    assembler = source.parents[3] / "bin/cmd_Decompiler.exe"
    for shader in json.loads((source / "bytecode-patches.json").read_text()):
        original = dump / f"{shader['hash']}.{shader['stage']}.cso"
        native = original.read_bytes()
        if hashlib.sha256(native).hexdigest() != shader["native_sha256"]:
            raise RuntimeError(f"Wrong native shader: {original}")
        lines = disassemble(native)
        for edit in reversed(shader["edits"]):
            start = edit["line"]
            end = start + len(edit["before"])
            if lines[start:end] != edit["before"]:
                raise RuntimeError(f"Patch anchor mismatch: {original}:{start}")
            lines[start:end] = edit["after"]
        destination = output / shader["file"]
        destination.parent.mkdir(parents=True, exist_ok=True)
        assembly = destination.with_suffix(".txt")
        assembly.write_text("\n".join(
            "                              " + line if line.startswith("{") else line
            for line in lines) + "\n")
        subprocess.run([str(assembler), "-a", str(assembly), "--copy-reflection", str(original)],
                       check=True, capture_output=True)
        binary = assembly.with_suffix(".shdr").read_bytes()
        actual = disassemble(binary)
        if actual != lines:
            raise RuntimeError("Assembly round-trip mismatch:\n" + "\n".join(
                difflib.unified_diff(lines, actual)))
        if signatures(native) != signatures(binary):
            raise RuntimeError(f"Native signatures changed: {original}")
        if hashlib.sha256(binary).hexdigest() != shader["patched_sha256"]:
            raise RuntimeError(f"Patched bytecode differs from the checked-in payload: {original}")
        destination.write_bytes(binary)
        print(f"Verified {shader['hash']}")


if __name__ == "__main__":
    main()
