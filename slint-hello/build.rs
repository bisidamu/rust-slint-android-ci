fn main() {
    // The desktop build renders headless with the software renderer, so glyphs
    // must be embedded. Android uses Slint's Skia backend and system fonts.
    let config = if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("android") {
        slint_build::CompilerConfiguration::new()
    } else {
        slint_build::CompilerConfiguration::new()
            .embed_resources(slint_build::EmbedResourcesKind::EmbedForSoftwareRenderer)
    };
    slint_build::compile_with_config("ui/app.slint", config).unwrap();
}
