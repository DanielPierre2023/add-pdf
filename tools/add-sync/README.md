# Upstream sync

`UPSTREAM_COMMIT` is the commit of storytold/pdfcraft that ADD PDF was last taken from. The
weekly sync reads it, renames the newer upstream changes the same way (PdfCraft -> ADD PDF,
`pdfcraft` -> `add-pdf`, `pdfcraft_` -> `add_pdf_`, `PdfCraft<Name>` -> `AddPdf<Name>`,
`ai.storyteller.pdfcraft` -> `com.addindividualsolutions.add-pdf`, storytold/pdfcraft ->
DanielPierre2023/add-pdf) and merges them, then moves it forward.

Kept as upstream wrote them, because files and other programs depend on them: the XFDF namespace
`https://github.com/storytold/pdfcraft#xfdf` and its `pdfcraft:keys` attribute, the
`/PdfCraftImageCrop` marked-content tag written into edited PDFs. The ArtCraft brand (`docs/brand/`, the Discord and getartcraft.com
links) stays out, and upstream's workflows are replaced by `.github/workflows/build.yml`.
