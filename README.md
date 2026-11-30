# kmpy-packaging

First Python-to-Kotlin port seeded from KotlinMania's KMP template at
`95834cc`. Upstream is [PyPA packaging 23.2][upstream]. The unmodified
Python sources and licenses are under `tmp/packaging-23.2/`. The release
archive SHA-256 is `16356d6984018e2039ac16b757a33c557124461af3b8368b9849a450d44b7c99`.

The generated modules are `__init__.py` → `kmInit.kt` and `_structures.py` →
`kmStructures.kt`. The latter is used by packaging’s
version comparator. `kmElffile.kt` additionally contains the explicit declaration-only port of
`ELFInvalid`, `EIClass`, `EIData`, and `EMachine` from `_elffile.py`.
Its binary `_read` method is generated separately as a typed helper, using the
shared `PyStruct` bridge. The `ELFFile` constructor and interpreter property
are not translated yet. Kotlin consumers use `.value`
for the upstream numeric enum values; these declarations do not implement
Python `IntEnum` coercion. The rest of packaging, including `version.py`,
is not translated yet. The emitted Kotlin is standalone: no Python runtime or
ANTLR dependency is needed to consume it. The original structure tests
are pinned as evidence and their behavioral checks live in `commonTest`.

```sh
./scripts/regenerate-python.sh --check
./gradlew --offline -Pproject.target.android=false jvmTest macosArm64Test
```

Regeneration uses the sibling `python-kotlin-antlr` CLI, or a binary set by
`PYTHON_KOTLIN_ANTLR`. Its `plan-modules` command derives both the filename and
Kotlin package from the path relative to the upstream `src/` directory. Only
package/provenance headers are added to the translated code. For the
binary method, `scripts/check-elf-binary-parity.sh` uses the upstream Python
implementation as a test oracle. It needs Python 3, a macOS ARM64 Kotlin/Native
compiler (`KONANC`), and the sibling bridge's built native KLIB.
Kotlin uses native `hashCode()`; no numeric equivalence with process-seeded
Python hashes is claimed. Python reflected ordering is represented by the
named sentinel methods rather than a Kotlin `Comparable` approximation.

[upstream]: https://github.com/pypa/packaging/tree/23.2

The generated sentinel classes implement `PyRichComparison` from
`kmpy-lang-bridge`; the build uses the sibling checkout as a local Gradle
composite. The common tests invoke the shared dispatcher against the generated
classes. This does not add general Python comparison-expression lowering or
translate `version.py` yet.
