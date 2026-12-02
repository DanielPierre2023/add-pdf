//! Windows only: embed version info (VERSIONINFO) into `add-pdf-cli.exe`, so Explorer's
//! Details tab, `(Get-Item add-pdf-cli.exe).VersionInfo` and inventory tools can read the version
//! and publisher, as they can for `add-pdf.exe` (`apps/add-pdf/build.rs`).
//!
//! On every other target this does nothing. A missing resource compiler is a warning, so a
//! cross-compile from macOS or Linux still links, unless `ADD_PDF_REQUIRE_WINRES=1` turns it
//! into an error (for release builds).

/// The in-box DLLs only printing uses (Windows.Data.Pdf draws the job, prntvpt reads the
/// driver's print capabilities). Trimmed Windows installations (NTLite) can lack them, and a
/// load-time import of a missing DLL stops the program before `main` (#2630). Delay-loaded, they
/// load on the first print; `add_pdf_print::spool` checks they exist before calling in.
/// Same list in `apps/add-pdf{,-cli}/build.rs`, `crates/print/build.rs` and `crates/print/src/spool.rs`.
const DELAY_LOADED: [&str; 2] = ["windows.data.pdf.dll", "prntvpt.dll"];

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-env-changed=ADD_PDF_REQUIRE_WINRES");
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }
    if std::env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc") {
        for dll in DELAY_LOADED {
            println!("cargo:rustc-link-arg-bins=/DELAYLOAD:{dll}");
        }
        println!("cargo:rustc-link-arg-bins=delayimp.lib");
    }
    let mut res = winresource::WindowsResource::new();
    res.set("ProductName", "ADD PDF")
        .set("FileDescription", "ADD PDF command-line tool")
        .set(
            "LegalCopyright",
            "Copyright (c) the PdfCraft contributors; modifications Copyright (c) 2026 ADD Individual Solutions Ltd. MIT OR Apache-2.0.",
        )
        .set("OriginalFilename", "add-pdf-cli.exe")
        .set("InternalName", "add-pdf-cli");
    if let Err(e) = res.compile() {
        if std::env::var_os("ADD_PDF_REQUIRE_WINRES").is_some() {
            println!("cargo::error=embedding Windows resources failed: {e}");
            return;
        }
        println!("cargo:warning=add-pdf-cli.exe built without version resources: {e}");
    }
}
