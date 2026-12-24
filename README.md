# rust + slint + android (CI)

Contoh kecil: hello world Rust, aplikasi Slint, dan APK Android yang di-build di GitHub Actions.

- `main.rs` — hello world Rust
- `slint-hello/` — aplikasi Slint. Versi desktop merender jendela 320x140 ke `output.ppm` tanpa display. Versi Android memakai `android_main` dan backend `android-activity`.
- `.github/workflows/ci.yml` — 3 job: Rust, Slint desktop, APK Android (NDK, arm64). Cache dipakai untuk Cargo dan `cargo-apk2`.

APK hasil build ada di artifact `slint-hello-apk` pada halaman Actions (debug APK, bisa dipasang dengan `adb install`).
