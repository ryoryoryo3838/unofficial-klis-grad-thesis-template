#!/usr/bin/env python3
"""Generate sort keys for ref.bib.

Behavior:
- For each entry lacking `sort-key`, compute a sort key:
  - If author contains Japanese characters, try to convert the family name to hiragana (pykakasi)
  - Else use the author's family name in lowercase
- Ensure each entry's `note` begins with the sort key followed by a vertical bar `|` and then the original note (if any)
- Add/normalize `sort-key` field in entries (do not overwrite existing unless normalize flag)

Usage: python tools/generate_sortkey.py path/to/ref.bib
"""
import sys
import re
from pathlib import Path

try:
    import bibtexparser
except Exception:
    print("Error: bibtexparser is required. Install with: pip install bibtexparser")
    sys.exit(1)

# optional: pykakasi for proper kana conversion
try:
    from pykakasi import kakasi
    kakasi_inst = kakasi()
    kakasi_inst.setMode("J","H")  # Japanese to Hiragana
    kakasi_inst.setMode("K","H")  # Katakana to Hiragana
    converter = kakasi_inst.getConverter()
except Exception:
    converter = None

JP_RE = re.compile(r"[\u3040-\u30ff\u4e00-\u9fff]")


def extract_family(author_field: str) -> str:
    # BibTeX author format: "Last, First and Last2, First2" or "First Last and ..."
    if not author_field:
        return ""
    first_author = author_field.split(" and ")[0].strip()
    if "," in first_author:
        family = first_author.split(",")[0].strip()
    else:
        parts = first_author.split()
        family = parts[-1] if parts else first_author
    return family


def to_hiragana(s: str) -> str:
    if converter:
        try:
            return converter.do(s)
        except Exception:
            return s
    # fallback: if it's already kana/kanji, return as-is (not ideal)
    return s


def normalize_latin(s: str) -> str:
    # reduce to ascii-ish lowercase; keep letters and spaces
    return re.sub(r"[^0-9a-z ]+", "", s.lower())


def main(bibpath: Path):
    with bibpath.open(encoding="utf-8") as f:
        bib_db = bibtexparser.load(f)

    changed = False
    for entry in bib_db.entries:
        # compute sortkey if missing
        sk = entry.get("sort-key") or entry.get("sortkey")
        if not sk:
            author = entry.get("author", "").strip()
            family = extract_family(author)
            if JP_RE.search(family):
                # Japanese: try convert to hiragana
                sk_val = to_hiragana(family)
            else:
                sk_val = normalize_latin(family)
            if not sk_val:
                # fallback to bib id
                sk_val = entry.get("ID","")
            # write sort-key
            entry["sort-key"] = sk_val
            changed = True
        else:
            # normalize existing (if Latin, lowercase)
            if JP_RE.search(sk):
                sk_val = sk
            else:
                sk_val = normalize_latin(sk)
            if sk != sk_val:
                entry["sort-key"] = sk_val
                changed = True
        # ensure note begins with "{sortkey}|"
        cur_note = entry.get("note","")
        prefix = f"{entry['sort-key']}|"
        if not cur_note.startswith(prefix):
            entry["note"] = prefix + (cur_note if cur_note else "")
            changed = True

    if changed:
        backup = bibpath.with_suffix(bibpath.suffix + ".bak")
        bibpath.replace(backup)
        # write new file
        writer = bibtexparser.bwriter.BibTexWriter()
        writer.indent = '    '
        with bibpath.open("w", encoding="utf-8") as f:
            f.write(writer.write(bib_db))
        print(f"Updated {bibpath} (backup saved as {backup})")
    else:
        print("No changes needed")


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: generate_sortkey.py path/to/ref.bib")
        sys.exit(2)
    main(Path(sys.argv[1]))
