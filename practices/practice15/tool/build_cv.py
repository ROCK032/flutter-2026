"""Regenerate the one-page CV."""
from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import SimpleDocTemplate, Paragraph
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "cv.pdf"
OUTPUT.parent.mkdir(exist_ok=True)
FONTS = Path("C:/Windows/Fonts")
pdfmetrics.registerFont(TTFont("CV", str(FONTS / "arial.ttf")))
pdfmetrics.registerFont(TTFont("CV-Bold", str(FONTS / "arialbd.ttf")))
pdfmetrics.registerFontFamily("CV", normal="CV", bold="CV-Bold", italic="CV")
INK = colors.HexColor("#18344A")
styles = {
    "name": ParagraphStyle("Name", fontName="CV-Bold", fontSize=23, leading=28,
                           textColor=INK, spaceAfter=4),
    "role": ParagraphStyle("Role", fontName="CV", fontSize=12, leading=16,
                           textColor=INK, spaceAfter=8),
    "body": ParagraphStyle("Body", fontName="CV", fontSize=10.4, leading=15,
                           spaceAfter=7),
    "section": ParagraphStyle("Section", fontName="CV-Bold", fontSize=12,
                              leading=16, textColor=INK, spaceBefore=15,
                              spaceAfter=7),
}

def paragraph(text, kind="body"):
    return Paragraph(text, styles[kind])

repo = "https://github.com/ROCK032/flutter-2026/tree/codex/practice15/practices/practice15"
release = "https://github.com/ROCK032/flutter-2026/releases/tag/v1.0.1"
story = [
    paragraph("Bassarbek Shynggyskhan", "name"),
    paragraph("Flutter Developer / Student", "role"),
    paragraph('Almaty, Kazakhstan<br/>'
              '<link href="mailto:s_bassarbek@kbtu.kz">s_bassarbek@kbtu.kz</link>'
              ' &nbsp; <link href="https://github.com/ROCK032">github.com/ROCK032</link>'),
    paragraph("Education", "section"),
    paragraph("<b>Kazakh-British Technical University (KBTU)</b><br/>"
              "Expected graduation: 2027"),
    paragraph("Project", "section"),
    paragraph("<b>Users - Flutter REST client</b>"),
    paragraph(
        "Multi-screen users directory with Provider state management, typed JSON models, "
        "a file cache for offline access, settings persistence and secure storage for a demo token. "
        "Includes 13 unit/widget tests and a signed ARM64 Android release. "
        "Sign-in is simulated.<br/>"
        '<link href="' + repo + '">github.com/ROCK032/flutter-2026 - Practice 15</link>'
    ),
    paragraph('<link href="' + release + '">Try the signed Android APK - Users 1.0.1 (2)</link>'),
    paragraph("Skills", "section"),
    paragraph("<b>Keep - practiced in coursework</b><br/>"
              "Flutter, Dart, Provider / ChangeNotifier, REST with http, JSON models, "
              "shared_preferences, flutter_secure_storage, file caching, unit and widget tests, "
              "Git, signed Android APK releases."),
    paragraph("<b>Learning</b><br/>"
              "Server-backed authentication, async cancellation and model lifetimes, "
              "cache expiry and recovery from corrupted data."),
]
document = SimpleDocTemplate(
    str(OUTPUT), pagesize=(595.28, 841.89), leftMargin=46, rightMargin=46,
    topMargin=42, bottomMargin=42, title="Bassarbek Shynggyskhan - Flutter CV",
    author="Bassarbek Shynggyskhan",
)
document.build(story)
reader = PdfReader(OUTPUT)
assert len(reader.pages) == 1, "CV must be exactly one page"
text = reader.pages[0].extract_text()
assert "s_bassarbek@kbtu.kz" in text and "2027" in text
links = [
    annotation.get_object().get("/A", {}).get("/URI")
    for annotation in reader.pages[0].get("/Annots", [])
]
assert repo in links and release in links
print(f"Created {OUTPUT}; one page; project and release links verified")
