# First native boundary: packaging 23.2
The version parser itself has no native calls. The manylinux policy module
tries `os.confstr` first and falls back to a ctypes lookup in the current
process. No nanobind dependency is present in the pinned Python source.
The first lookup is optional and missing glibc must not turn into a link error.

```sh
../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe inspect-abi \
  tmp/packaging-23.2/src/packaging/_manylinux.py
```

Observed: `CDLL(None)`, `gnu_get_libc_version`, `restype=c_char_p`, one
zero-argument call, **no** `argtypes`. That is not enough to infer a general
C signature. The glibc [public header][header] declares `const char *(void)`,
and its [implementation][implementation] returns process-owned static storage.
A port must copy/decode the string, not free it, and preserve the missing-symbol
path. Use the Rust emitter's optional POSIX symbol lookup / C sidecar pattern
after ABI mapping is verified. For unsupported targets keep capability absent;
do not substitute the macOS version or hard-code a Linux result. No bridge is
called or emitted by this inspection step.

[header]: https://raw.githubusercontent.com/bminor/glibc/master/include/gnu/libc-version.h
[implementation]: https://raw.githubusercontent.com/bminor/glibc/master/csu/version.c
