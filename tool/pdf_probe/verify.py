"""Verify the generated document with a parser independent of dart_pdf."""

import argparse
from pathlib import Path

from pypdf import PdfReader


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify(path, first_checked):
    reader = PdfReader(path, strict=True)
    require(len(reader.pages) == 2, "Expected two pages")
    form = reader.trailer["/Root"]["/AcroForm"]
    require("/XFA" not in form, "Unexpected XFA data")
    widgets = [
        annotation
        for page in reader.pages
        for annotation in page.get("/Annots", [])
    ]
    require(
        [len(page.get("/Annots", [])) for page in reader.pages] == [2, 1],
        "Expected two widgets on page one and one on page two",
    )
    fields = form["/Fields"]
    require(len(fields) == 3 and set(fields) == set(widgets), "Form/widget references differ")

    expected_states = ["/Yes" if first_checked else "/Off", "/Yes", "/Off"]
    for index, (reference, state) in enumerate(zip(widgets, expected_states), 1):
        field = reference.get_object()
        field_id = f"item_00000000-0000-4000-8000-00000000000{index}"
        require(field["/T"] == field_id, f"Unexpected widget identity {index}")
        require(field["/Subtype"] == "/Widget", f"Wrong annotation {field_id}")
        require(field["/FT"] == "/Btn", f"Wrong field type {field_id}")
        disallowed_flags = 1 | (1 << 15) | (1 << 16)
        require(
            not (int(field.get("/Ff", 0)) & disallowed_flags),
            f"Read-only, radio or push-button flags set on {field_id}",
        )
        require(field["/V"] == state and field["/AS"] == state, f"Wrong state {field_id}")
        appearances = field["/AP"]["/N"]
        require(set(appearances) == {"/Off", "/Yes"}, f"Missing states on {field_id}")
        require(
            appearances["/Off"].get_data() != appearances["/Yes"].get_data(),
            f"Identical appearances on {field_id}",
        )

    print(f"PASS: two pages, three editable checkbox widgets, states {expected_states}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("--first-checked", action="store_true")
    arguments = parser.parse_args()
    verify(arguments.pdf, arguments.first_checked)
