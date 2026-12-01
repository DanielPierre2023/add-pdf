//! The ADD brand mark of ADD Individual Solutions Ltd: ADD PDF's app icon (`assets/app-icon/`), drawn
//! from its SVG through the framework's SVG source, which bounds the decode and draws nothing for
//! bytes it cannot read. It replaces the ArtCraft mark of the original PdfCraft, which is not part
//! of ADD PDF.

use craft::ui::contract::Show as _;
use craft::ui::display::{Picture, PictureSize};

/// The labelled app icon, for marks drawn at 32 points or more.
pub(crate) const MARK: &[u8] = include_bytes!("../../../assets/app-icon/add-pdf.svg");

/// The square ADD mark at `size`.
pub(crate) fn mark(ui: &mut egui::Ui, size: PictureSize) {
    let _ = Picture::svg("ADD PDF".to_string(), MARK).extent(size).show(ui);
}
