# BlooClean — Blood setup (remember)

- Blood toolchain: from https://github.com/anomalyco/blood, installed via
  `curl -fsSL https://blood-lang.org/install.sh | sh`
  → `~/.blood/bin/blood` (default toolchain v0.0.28, `blood 0.0.28 (#de7e0ab5)`).
  Always `export PATH="$HOME/.blood/bin:$PATH"` first.
- Read the Blood skill before writing Blood code:
  `~/.blood/toolchains/v0.0.28/share/skill/SKILL.md`
  (also `blood guide <topic>`: ui, packages, ffi, effects, std, …).
- Workflow per skill: before coding run `blood pkg search <kw>` and
  `blood map --sig 'std.*<kw>*'` before hand-rolling helpers; inner loop
  `blood test`; finish gate `blood check` + `blood lint`; `blood build` for binaries.
- Idioms: `pub`/`priv` items, `@derive(Copy)`, `let i: u64 = 0` (never `let mut`),
  `f(mut x)`/`f(move x)`, `.len()` not `.len`, `"hi $name"` interpolation,
  `pub fn main() -> u8`, `provide { … } { … }`, no trailing `;`.
- Linux native UI (`pkg/ui`) needs, per pkg/ui/README.md: Clang 19+,
  a Vulkan driver, wgpu-native v29 at `~/.local/wgpu-native`
  (include/webgpu/ + lib/libwgpu_native.so), dev packages for Wayland/XCB/
  xkbcommon/FreeType/HarfBuzz/Fontconfig. Build via the documented
  `BLOOD_CC=$PWD/wgpu-clang blood build …` wrapper (`./wgpu-clang` in repo root).
- Pre-alpha warning: no back-compat before 1.0; crypto/TLS unaudited, not for production.
