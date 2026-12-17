"""Check both public PDFs with Poppler before copying either one to CVs/."""

import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


COMMON_LINKS = {
    "https://github.com/AlejandroIglesiasCalvo",
    "https://github.com/AlejandroIglesiasCalvo/Awesome-CV/tree/master/Certifications",
    "https://www.linkedin.com/in/alejandro-iglesias-calvo/",
    "https://barplayadeporcia.es/",
    "https://qdamos.net/",
}


def check(directory, lang, portfolio, sections):
    pdf = directory / f"{lang}.pdf"

    def read(*args):
        return subprocess.check_output(args, encoding="utf-8")

    def require(condition, reason):
        if not condition:
            raise SystemExit(f"{pdf}: {reason}")

    log = pdf.with_suffix(".log").read_text(encoding="utf-8")
    require("Overfull" not in log and "LaTeX Font Warning" not in log, "overflow or missing font")
    boxes = ET.fromstring(read("pdftotext", "-bbox", pdf, "-"))
    pages = boxes.findall(".//{*}page")
    require(len(pages) == 2, "expected two pages")
    for page, section in zip(pages, sections):
        width, height = (float(page.get(k)) for k in ("width", "height"))
        require(abs(width - 595.28) < 0.1 and abs(height - 841.89) < 0.1, "expected A4")
        words = page.findall(".//{*}word")
        require(section in " ".join(w.text for w in words), f"missing {section}")
        for w in words:
            x, y, right, bottom = (float(w.get(k)) for k in ("xMin", "yMin", "xMax", "yMax"))
            require(x >= 42 and right <= width - 42 and y >= 35 and bottom <= height - 35,
                    "text in page margin")

    fonts = read("pdffonts", pdf).splitlines()[2:]
    require(fonts and all(f.split()[-5:-2] == ["yes", "yes", "yes"] for f in fonts),
            "expected embedded subsets with Unicode maps")
    urls = [row.split()[-1] for row in read("pdfinfo", "-url", pdf).splitlines()[1:]]
    require(set(urls) == COMMON_LINKS | {portfolio}, "unexpected link destinations")
    text = read("pdftotext", pdf, "-")
    require(not re.search(r"@|(?:\d[ .-]?){9}|WordPress", text, re.I),
            "possible contact details or obsolete technology")
    print(f"{pdf}: two A4 pages, {len(fonts)} embedded fonts, {len(urls)} links")


if __name__ == "__main__":
    path = Path(sys.argv[1])
    check(path, "es", "https://alejandroiglesiascalvo.github.io/",
          ("Experiencia profesional", "Productos y proyectos propios"))
    check(path, "en", "https://alejandroiglesiascalvo.github.io/en/",
          ("Professional experience", "Independent products and projects"))
