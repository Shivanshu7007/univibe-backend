#!/usr/bin/env python3
import json
import re
import sys
import xml.etree.ElementTree as ET
import zipfile

MAIN_NS = {"main": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}


def column_index(cell_ref: str) -> int:
    letters = re.match(r"[A-Z]+", cell_ref or "")
    if not letters:
        return 0
    result = 0
    for char in letters.group(0):
        result = result * 26 + (ord(char) - 64)
    return result - 1


def parse_shared_strings(zf: zipfile.ZipFile) -> list[str]:
    try:
      raw = zf.read("xl/sharedStrings.xml")
    except KeyError:
      return []

    root = ET.fromstring(raw)
    strings = []
    for item in root.findall("main:si", MAIN_NS):
        texts = [node.text or "" for node in item.findall(".//main:t", MAIN_NS)]
        strings.append("".join(texts))
    return strings


def parse_cell(cell: ET.Element, shared_strings: list[str]) -> str | None:
    value_node = cell.find("main:v", MAIN_NS)
    if value_node is None or value_node.text is None:
        return None
    if cell.attrib.get("t") == "s":
        return shared_strings[int(value_node.text)]
    return value_node.text


def parse_rows(path: str) -> list[dict]:
    with zipfile.ZipFile(path) as zf:
        shared_strings = parse_shared_strings(zf)
        root = ET.fromstring(zf.read("xl/worksheets/sheet1.xml"))

    header = None
    rows = []
    for row in root.findall(".//main:sheetData/main:row", MAIN_NS):
        row_number = int(row.attrib.get("r", "0"))
        values: list[str | None] = []
        for cell in row.findall("main:c", MAIN_NS):
            index = column_index(cell.attrib.get("r", ""))
            while len(values) <= index:
                values.append(None)
            values[index] = parse_cell(cell, shared_strings)

        if row_number == 3:
            header = values
            continue

        if row_number < 4 or not header:
            continue

        mapped = {}
        for idx, column_name in enumerate(header):
            if column_name:
                mapped[column_name] = values[idx] if idx < len(values) else None
        rows.append(mapped)
    return rows


def main() -> int:
    if len(sys.argv) != 2:
        raise SystemExit("Usage: import_aishe_xlsx.py /absolute/path/to/file.xlsx")

    rows = parse_rows(sys.argv[1])
    json.dump(rows, sys.stdout, ensure_ascii=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
