use slint::platform::software_renderer::{MinimalSoftwareWindow, RepaintBufferType};
use slint::Rgb8Pixel;
use slint::platform::{Platform, WindowAdapter};
use std::rc::Rc;

slint::include_modules!();

struct HeadlessPlatform {
    window: Rc<MinimalSoftwareWindow>,
}

impl Platform for HeadlessPlatform {
    fn create_window_adapter(&self) -> Result<Rc<dyn WindowAdapter>, slint::PlatformError> {
        Ok(self.window.clone())
    }
}

fn main() -> Result<(), slint::PlatformError> {
    let window = MinimalSoftwareWindow::new(RepaintBufferType::NewBuffer);
    slint::platform::set_platform(Box::new(HeadlessPlatform {
        window: window.clone(),
    }))
    .unwrap();

    window.set_size(slint::WindowSize::Physical(slint::PhysicalSize::new(320, 140)));
    let ui = AppWindow::new()?;
    ui.show()?;

    let size = ui.window().size();
    let mut buffer = vec![Rgb8Pixel::default(); (size.width * size.height) as usize];
    window.draw_if_needed(|renderer| {
        renderer.render(&mut buffer, size.width as usize);
    });

    let mut ppm = format!("P6\n{} {}\n255\n", size.width, size.height).into_bytes();
    for p in &buffer {
        ppm.extend_from_slice(&[p.r, p.g, p.b]);
    }
    std::fs::write("output.ppm", ppm).unwrap();
    println!("Rendered {}x{} -> output.ppm", size.width, size.height);
    Ok(())
}
