"""Verify ABI and 16 KiB native segment alignment in the final APK."""

import hashlib
import struct
import sys
import zipfile


PAGE = 16 * 1024
ITALIAN_MODEL_SHA256 = "b8f89e1e785118dac4d51ae042c029a64edb5c3ee42ef73027a6d412748d8827"


def verify_elf(name, data):
    if data[:6] != b"\x7fELF\x02\x01" or struct.unpack_from("<H", data, 18)[0] != 183:
        raise ValueError(f"{name}: expected an AArch64 ELF64 library")
    offset = struct.unpack_from("<Q", data, 32)[0]
    stride, count = struct.unpack_from("<HH", data, 54)
    segments = [struct.unpack_from("<IIQQQQQQ", data, offset + index * stride)
                for index in range(count)]
    loads = [segment for segment in segments if segment[0] == 1]
    if not loads or any(alignment < PAGE or (file_offset - virtual) % PAGE
                        for _, _, file_offset, virtual, _, _, _, alignment in loads):
        raise ValueError(f"{name}: PT_LOAD alignment below 16 KiB")


def verify_apk(path):
    with zipfile.ZipFile(path) as apk:
        libraries = [name for name in apk.namelist()
                     if name.startswith("lib/") and name.endswith(".so")]
        if not libraries or any(not name.startswith("lib/arm64-v8a/") for name in libraries):
            raise ValueError("The APK must contain ARM64 libraries exclusively")
        for name in libraries:
            verify_elf(name, apk.read(name))
        model = apk.read("assets/tessdata/ita.traineddata")
        if hashlib.sha256(model).hexdigest() != ITALIAN_MODEL_SHA256:
            raise ValueError("The bundled Italian OCR model does not match the pinned checksum")
        print(f"{len(libraries)} ARM64 libraries with 16 KiB ELF alignment; Italian OCR model included")


if __name__ == "__main__":
    verify_apk(sys.argv[1])
