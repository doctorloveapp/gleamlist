"""Verify PDFs produced by shopping_pdf_test.dart with the independent pypdf parser."""

import json
import sys
from pathlib import Path

from pypdf import PdfReader


def widgets(reader):
    return [ref for page in reader.pages for ref in page.get("/Annots", [])]


def main(folder):
    reader = PdfReader(folder / "sample.pdf", strict=True)
    expected = json.loads((folder / "expected.json").read_text(encoding="utf-8"))
    assert len(reader.pages) >= 3
    names = [ref.get_object()["/T"] for ref in widgets(reader)]
    assert names == ["item_" + row["id"] for row in expected]
    assert len(set(names)) == len(names)
    form = reader.trailer["/Root"]["/AcroForm"]
    assert "/XFA" not in form and set(form["/Fields"]) == set(widgets(reader))
    for ref, row in zip(widgets(reader), expected, strict=True):
        field = ref.get_object()
        assert field["/FT"] == "/Btn" and field["/Subtype"] == "/Widget"
        assert field["/TU"] == row["name"]
        assert not int(field.get("/Ff", 0)) & (1 | 1 << 15 | 1 << 16)
        state = "/Yes" if row["checked"] else "/Off"
        assert field["/V"] == field["/AS"] == field["/DV"] == state
        ap = field["/AP"]["/N"]
        assert set(ap) == {"/Yes", "/Off"}
        assert ap["/Yes"].get_data() != ap["/Off"].get_data()
    content = [page.extract_text() for page in reader.pages]
    assert "14 dicembre 2026" in content[0] and "0,5 kg" in content[0]
    assert content[0].index("Caffè") < content[0].index("Pere") < content[0].index("Coop")
    assert "\n".join(content).count("Mozzarelle") == 2
    assert content[-1].index("Lidl") < content[-1].index("Prodotti acquistati")
    assert content[-1].index("Prodotti acquistati") < content[-1].index("Tè verde")
    assert "indicazioni" in "\n".join(content)
    assert len(reader.pages[0].images) >= 1
    for page in reader.pages:
        assert abs(float(page.mediabox.width) - 419.53) < 1
        page_refs = page["/Annots"]
        rectangles = [ref.get_object()["/Rect"] for ref in page_refs]
        assert all(
            abs(r[2] - r[0] - 62) < .01 and abs(r[3] - r[1] - 40) < .01
            and r[1] >= 29.99 and r[3] <= float(page.mediabox.height) - 30
            for r in rectangles
        )
        assert all(a[1] >= b[3] - .01 for a, b in zip(rectangles, rectangles[1:]))
        headings = []
        def find_heading(text, _ctm, matrix, _font, _size):
            # Headings start at x=38. Purchased store details are aligned with the product.
            if text.strip() in {"Lidl", "Coop", "Prodotti acquistati"} and abs(matrix[4] - 38) < .1:
                headings.append(matrix[5])
        page.extract_text(visitor_text=find_heading)
        assert all(any(rect[3] < y for rect in rectangles) for y in headings)
        fonts = page["/Resources"]["/Font"].values()
        assert any(
            "/FontFile2" in font.get_object()["/DescendantFonts"][0]
            .get_object()["/FontDescriptor"]
            for font in fonts if font.get_object()["/Subtype"] == "/Type0"
        )
    empty = PdfReader(folder / "empty.pdf", strict=True)
    assert len(empty.pages) == 1 and not widgets(empty)
    long = PdfReader(folder / "long.pdf", strict=True)
    assert len(long.pages) > 1 and len(widgets(long)) == 1
    assert sum(page.extract_text().count("Indicazione") for page in long.pages) == 165
    print(f"{len(reader.pages)} pagine A5, {len(names)} campi, contenuti e apparenze verificati")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
