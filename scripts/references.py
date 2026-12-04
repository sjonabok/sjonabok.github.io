#!/usr/bin/env python3
"""Write references.bib for the References page from the digitiser's own lists,
so nothing is typed by hand: Íslensk sjónabók (2009), the Icelandic manuscripts
(gallery/map/manuscripts.csv) and the printed and manuscript pattern books that
have charts in the gallery (books/books.csv, status "partly digitised").

Usage (from this folder): python3 scripts/references.py [--manuscripts-only] [DIGITISER] > references.bib
--manuscripts-only leaves out the printed books (used for Sjónabókarstafróf).
"""
import csv
import re
import sys
from pathlib import Path

args = [a for a in sys.argv[1:] if not a.startswith("--")]
only_ms = "--manuscripts-only" in sys.argv
dg = Path(args[0] if args else "digitiser")


def esc(s):
    return s.replace("&", r"\&").replace("%", r"\%").strip()


def key(s):
    s = s.replace("Þ", "Th").replace("þ", "th").replace(".", "")
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")


def entry(kind, k, **f):
    body = ",\n".join(f"  {n} = {{{esc(v)}}}" for n, v in f.items() if v)
    return f"@{kind}{{{k},\n{body}\n}}\n"


out = [
    "% Written by scripts/references.py from the digitiser's books/books.csv and\n"
    "% gallery/map/manuscripts.csv. Do not edit by hand; rerun the script.\n",
    entry("book", "islensk-sjonabok-2009",
          author="{Heimilisiðnaðarfélag Íslands} and {Listaháskóli Íslands} and {Þjóðminjasafn Íslands}",
          title="Íslensk sjónabók: Ornaments and Patterns Found in Iceland",
          publisher="Heimilisiðnaðarfélag Íslands, Listaháskóli Íslands and Þjóðminjasafn Íslands",
          address="Reykjavík", year="2009"),
]

for r in csv.DictReader(open(dg / "gallery/map/manuscripts.csv", encoding="utf-8")):
    who = r["who"]
    note = "" if who in ("unknown", "later owner(s)") else f"Associated with {who}"
    out.append(entry("misc", "ms-" + key(r["id"]),
                     title=f"Pattern book (sjónabók), {{{r['id']}}}",
                     howpublished=f"Manuscript, {r['repository']}",
                     year=r["when_label"].replace("no date on record", "n.d."),
                     note=note))

if not only_ms:
    for r in csv.DictReader(open(dg / "books/books.csv", encoding="utf-8")):
        if not r["status"].startswith("partly digitised"):
            continue
        author = re.sub(r"\s*\([^)]*\)", "", r["author"]).replace(";", " and")
        extra = ""
        if author[:1].islower():          # "designs probably by ...": not a plain author
            extra, author = author[0].upper() + author[1:], ""
        held = ", ".join(x for x in (r["holder"], r["accession"]) if x)
        out.append(entry("book", r["code"],
                         author="{" + author + "}" if author else "",
                         title=r["title"], publisher=r["publisher"],
                         address=r["place"], year=r["year"],
                         note=". ".join(x for x in (extra, f"Held by {held}" if held else "") if x),
                         url=r["record_url"]))

sys.stdout.write("\n".join(out))
