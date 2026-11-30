#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
bridge=${KMPY_BRIDGE_KLIB:-"$root/../kmpy-lang-bridge/build/classes/kotlin/macosArm64/main/klib/kmpy-lang-bridge"}
compiler=${KONANC:-konanc}
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/elf-binary-parity.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
PYTHONPATH="$root/tmp/packaging-23.2/src" python3 -B - <<'PY' > "$scratch/python.txt"
import io
import struct

from packaging._elffile import ELFFile

formats = ["16B", "<HHIIIIIHHH", ">HHIIIIIHHH", "<HHIQQQIHHH", ">HHIQQQIHHH",
           "<IIIIIIII", ">IIIIIIII", "<IIQQQQQQ", ">IIQQQQQQ"]
for fmt in formats:
    parser = ELFFile.__new__(ELFFile)
    parser._f = io.BytesIO(bytes((index * 37 + 193) % 256 for index in range(struct.calcsize(fmt))))
    print(fmt + ":" + ",".join(map(str, parser._read(fmt))))
    parser._f = io.BytesIO(b"\0")
    try:
        parser._read(fmt)
    except struct.error as exc:
        print(str(exc))
    else:
        raise AssertionError("short buffer was accepted")
PY
cat > "$scratch/Probe.kt" <<'KT'
package io.github.kotlinmania.packaging

import io.github.kotlinmania.kmpy.lang.PyBinaryReader
import io.github.kotlinmania.kmpy.lang.PyStructError

fun main() {
    val formats = listOf(
        "16B", "<HHIIIIIHHH", ">HHIIIIIHHH", "<HHIQQQIHHH", ">HHIQQQIHHH",
        "<IIIIIIII", ">IIIIIIII", "<IIQQQQQQ", ">IIQQQQQQ",
    )
    for (fmt in formats) {
        val values = elfFileRead(PyBinaryReader { size -> ByteArray(size) { (it * 37 + 193).toByte() } }, fmt)
        println("$fmt:${values.joinToString(",")}")
        try {
            elfFileRead(PyBinaryReader { byteArrayOf(0) }, fmt)
            error("short buffer was accepted")
        } catch (error: PyStructError) {
            println(error.message)
        }
    }
}
KT
"$compiler" -entry io.github.kotlinmania.packaging.main -library "$bridge" \
    "$root/src/common/commonMain/kotlin/io/github/kotlinmania/packaging/kmElffile.kt" \
    "$scratch/Probe.kt" -o "$scratch/elf-parity"
"$scratch/elf-parity.kexe" > "$scratch/kotlin.txt"
diff -u "$scratch/python.txt" "$scratch/kotlin.txt"
echo 'PASS: generated Kotlin and upstream Python agree on all nine formats and short-read errors'
