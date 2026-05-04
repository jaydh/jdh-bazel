"""Module extension: platform-specific binary repos shared across projects."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive", "http_file")
load("//bzl:deb_archive.bzl", "deb_archive")

# ── Version pins ──────────────────────────────────────────────────────────────

_TAILWIND_VERSION = "3.4.16"
_TAILWIND_MAC_VERSION = "3.4.17"  # macOS arm64 lags one patch
_WASM_OPT_VERSION = "126"
_WASM_BINDGEN_VERSION = "0.2.118"
_CARGO_AUDIT_VERSION = "0.22.1"
_ZSTD_VERSION = "1.5.7"

# ── Build-file templates ──────────────────────────────────────────────────────

_WASM_OPT_BUILD = """
exports_files(["bin/wasm-opt"])
filegroup(name = "binary", srcs = ["bin/wasm-opt"], visibility = ["//visibility:public"])
"""

_CARGO_AUDIT_BUILD = """
exports_files(["cargo-audit"])
filegroup(name = "binary", srcs = ["cargo-audit"], visibility = ["//visibility:public"])
"""

def _wasm_bindgen_build(platform_name):
    return """
load("@bazel_skylib//rules:native_binary.bzl", "native_binary")
native_binary(
    name = "{name}",
    src = "wasm-bindgen",
    out = "{name}",
    visibility = ["//visibility:public"],
)
""".format(name = platform_name)

# ── Extension implementation ──────────────────────────────────────────────────

def _binaries_impl(_ctx):
    # TailwindCSS
    http_file(
        name = "tailwind_linux_x86_64",
        executable = True,
        sha256 = "33f254b54c8754f16efbe2be1de38ca25192630dc36f164595a770d4bbf4d893",
        url = "https://github.com/tailwindlabs/tailwindcss/releases/download/v{v}/tailwindcss-linux-x64".format(v = _TAILWIND_VERSION),
    )
    http_file(
        name = "tailwind_linux_arm64",
        executable = True,
        sha256 = "1e6746bba6f3d34d7550889a1a009ab90ee3794a5ebce60ed10688ad10680a87",
        url = "https://github.com/tailwindlabs/tailwindcss/releases/download/v{v}/tailwindcss-linux-arm64".format(v = _TAILWIND_VERSION),
    )
    http_file(
        name = "tailwind_mac_arm64",
        executable = True,
        sha256 = "a1d0c7985759accca0bf12e51ac1dcbf0f6cf2fffb62e6e0f62d091c477a10a3",
        url = "https://github.com/tailwindlabs/tailwindcss/releases/download/v{v}/tailwindcss-macos-arm64".format(v = _TAILWIND_MAC_VERSION),
    )

    # wasm-opt (Binaryen)
    _binaryen_base = "https://github.com/WebAssembly/binaryen/releases/download/version_{v}/binaryen-version_{v}".format(v = _WASM_OPT_VERSION)
    _binaryen_pfx = "binaryen-version_{v}".format(v = _WASM_OPT_VERSION)
    http_archive(
        name = "wasm_opt_linux_x86_64",
        build_file_content = _WASM_OPT_BUILD,
        sha256 = "e487e0eac1f02a6739816c617270b033e5d3f8ca90439301fd0286460322fd76",
        strip_prefix = _binaryen_pfx,
        urls = [_binaryen_base + "-x86_64-linux.tar.gz"],
    )
    http_archive(
        name = "wasm_opt_linux_arm64",
        build_file_content = _WASM_OPT_BUILD,
        sha256 = "4013cbcee8928abca015884e3f89d01804f6e1d9f40a4ea01dcdd0aba3e609f5",
        strip_prefix = _binaryen_pfx,
        urls = [_binaryen_base + "-aarch64-linux.tar.gz"],
    )
    http_archive(
        name = "wasm_opt_macos_arm64",
        build_file_content = _WASM_OPT_BUILD,
        sha256 = "3f1e1379894944531501a8ccc6b59c57f0c7a00fc136dd933f8a6b0c53515a88",
        strip_prefix = _binaryen_pfx,
        urls = [_binaryen_base + "-arm64-macos.tar.gz"],
    )

    # wasm-bindgen
    _wbg_base = "https://github.com/rustwasm/wasm-bindgen/releases/download/{v}/wasm-bindgen-{v}".format(v = _WASM_BINDGEN_VERSION)
    http_archive(
        name = "wasm_bindgen_linux_x86_64",
        build_file_content = _wasm_bindgen_build("wasm_bindgen_linux_x86_64"),
        sha256 = "00b519c9fc2d6e087265da1a00f29160bfcc6a823993482bc2e691910287427b",
        strip_prefix = "wasm-bindgen-{v}-x86_64-unknown-linux-musl".format(v = _WASM_BINDGEN_VERSION),
        urls = [_wbg_base + "-x86_64-unknown-linux-musl.tar.gz"],
    )
    http_archive(
        name = "wasm_bindgen_linux_arm64",
        build_file_content = _wasm_bindgen_build("wasm_bindgen_linux_arm64"),
        sha256 = "e8b75bf5055c189af5e4842bf7c58f616880fb8505a10f7cd575353a9f4e2dba",
        strip_prefix = "wasm-bindgen-{v}-aarch64-unknown-linux-gnu".format(v = _WASM_BINDGEN_VERSION),
        urls = [_wbg_base + "-aarch64-unknown-linux-gnu.tar.gz"],
    )
    http_archive(
        name = "wasm_bindgen_mac_arm64",
        build_file_content = _wasm_bindgen_build("wasm_bindgen_mac_arm64"),
        sha256 = "f76553ae8d084dc3e96a7cef748813bf2dac4d78326166409328fc74646eef76",
        strip_prefix = "wasm-bindgen-{v}-aarch64-apple-darwin".format(v = _WASM_BINDGEN_VERSION),
        urls = [_wbg_base + "-aarch64-apple-darwin.tar.gz"],
    )

    # cargo-audit
    _ca_base = "https://github.com/rustsec/rustsec/releases/download/cargo-audit/v{v}/cargo-audit".format(v = _CARGO_AUDIT_VERSION)
    http_archive(
        name = "cargo_audit_linux_x86_64",
        build_file_content = _CARGO_AUDIT_BUILD,
        sha256 = "c32506f338bdcdaef5a17fb9f33abb6ecf9561324cfd34237fd335f9283a1eab",
        strip_prefix = "cargo-audit-x86_64-unknown-linux-musl-v{v}".format(v = _CARGO_AUDIT_VERSION),
        urls = [_ca_base + "-x86_64-unknown-linux-musl-v{v}.tgz".format(v = _CARGO_AUDIT_VERSION)],
    )
    http_archive(
        name = "cargo_audit_linux_arm64",
        build_file_content = _CARGO_AUDIT_BUILD,
        sha256 = "4c8df835ee484441bd2c8c6bcac28c4ce4b4058ba9e7477cb9e0012fe7769f66",
        strip_prefix = "cargo-audit-aarch64-unknown-linux-gnu-v{v}".format(v = _CARGO_AUDIT_VERSION),
        urls = [_ca_base + "-aarch64-unknown-linux-gnu-v{v}.tgz".format(v = _CARGO_AUDIT_VERSION)],
    )
    http_archive(
        name = "cargo_audit_macos_x86_64",
        build_file_content = _CARGO_AUDIT_BUILD,
        sha256 = "582d104a2a4bdb127c6bf6d056d89eede40686d11f52e4bc1765132ec99d2fca",
        strip_prefix = "cargo-audit-x86_64-apple-darwin-v{v}".format(v = _CARGO_AUDIT_VERSION),
        urls = [_ca_base + "-x86_64-apple-darwin-v{v}.tgz".format(v = _CARGO_AUDIT_VERSION)],
    )

    # zstd shared libs (needed by jaydanhoward OCI image)
    _zstd_base = "http://ftp.us.debian.org/debian/pool/main/libz/libzstd/libzstd1_{v}+dfsg-1".format(v = _ZSTD_VERSION)
    deb_archive(
        name = "zstd_deb_amd64",
        build_file_content = """
exports_files(["usr/lib/x86_64-linux-gnu/libzstd.so.1.5.7"])
filegroup(name = "file", srcs = ["usr/lib/x86_64-linux-gnu/libzstd.so.1.5.7"], visibility = ["//visibility:public"])
""",
        sha256 = "2f6a2aeacfc925eba8b00ac9139bc4bfccf8cacb09eb93de067074b26948eef9",
        urls = [_zstd_base + "_amd64.deb"],
    )
    deb_archive(
        name = "zstd_deb_arm64",
        build_file_content = """
exports_files(["usr/lib/aarch64-linux-gnu/libzstd.so.1.5.7"])
filegroup(name = "file", srcs = ["usr/lib/aarch64-linux-gnu/libzstd.so.1.5.7"], visibility = ["//visibility:public"])
""",
        sha256 = "924540bd59fdbfa77a0604360efdaca54411a43daf11c7e002a3c64791b67448",
        urls = [_zstd_base + "_arm64.deb"],
    )

binaries = module_extension(implementation = _binaries_impl)
