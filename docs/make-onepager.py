"""One-page before/after PDF for the Fire TV debloat + reskin."""
import sys
from reportlab.lib.colors import HexColor, white
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.fonts import addMapping

FONTS = "/System/Library/Fonts/Supplemental"
pdfmetrics.registerFont(TTFont("Arial", f"{FONTS}/Arial.ttf"))
pdfmetrics.registerFont(TTFont("Arial-Bold", f"{FONTS}/Arial Bold.ttf"))
pdfmetrics.registerFont(TTFont("CourierNew", f"{FONTS}/Courier New.ttf"))
addMapping("Arial", 0, 0, "Arial")
addMapping("Arial", 1, 0, "Arial-Bold")

IMG, OUT = sys.argv[1], sys.argv[2]
W, H = letter
M = 30
INK, MUTED, FAINT = HexColor("#16171B"), HexColor("#5C5F66"), HexColor("#8A8D93")
BAD, GOOD, LINE = HexColor("#C2410C"), HexColor("#15803D"), HexColor("#E3E4E8")
DARK = HexColor("#121316")

body = ParagraphStyle("b", fontName="Arial", fontSize=7.6, leading=10.2, textColor=INK)
cap = ParagraphStyle("c", parent=body, fontSize=7.4, leading=9.6, textColor=MUTED)
head = ParagraphStyle("h", fontName="Arial-Bold", fontSize=9.5, leading=12, textColor=INK)

c = canvas.Canvas(OUT, pagesize=letter)
c.setTitle("Fire TV, Unbloated")
c.setAuthor("vasrago")


def para(text, style, x, top, width):
    p = Paragraph(text, style)
    _, h = p.wrapOn(c, width, 1000)
    p.drawOn(c, x, top - h)
    return top - h


def shot(name, x, top, w):
    h = w * 9 / 16
    c.saveState()
    path = c.beginPath()
    path.roundRect(x, top - h, w, h, 5)
    c.clipPath(path, stroke=0, fill=0)
    c.drawImage(f"{IMG}/{name}.jpg", x, top - h, w, h)
    c.restoreState()
    c.setStrokeColor(LINE)
    c.setLineWidth(0.6)
    c.roundRect(x, top - h, w, h, 5, stroke=1, fill=0)
    return top - h


def tag(text, color, x, y):
    c.setFont("Arial-Bold", 7.5)
    w = c.stringWidth(text, "Arial-Bold", 7.5) + 12
    c.setFillColor(color)
    c.roundRect(x, y - 3.5, w, 13, 6.5, stroke=0, fill=1)
    c.setFillColor(white)
    c.drawString(x + 6, y, text)
    return w


# Header band
c.setFillColor(DARK)
c.rect(0, H - 74, W, 74, stroke=0, fill=1)
c.setFillColor(white)
c.setFont("Arial-Bold", 23)
c.drawString(M, H - 38, "Fire TV, Unbloated")
c.setFillColor(HexColor("#A8ABB2"))
c.setFont("Arial", 9.2)
c.drawString(M, H - 56, "Amazon Fire TV 55\" 4-Series  ·  an ad-free, Apple TV-style home screen"
             "  ·  no root, no jailbreak, no app ever signed out")
c.setFont("Arial", 8)
c.drawRightString(W - M, H - 38, "October 2026")

# Side by side
top = H - 74 - 20
col = (W - 2 * M - 14) / 2
xb, xa = M, M + col + 14
tag("BEFORE", BAD, xb, top - 4)
c.setFillColor(INK)
c.setFont("Arial-Bold", 9)
c.drawString(xb + 52, top - 4, "Amazon's home screen")
tag("AFTER", GOOD, xa, top - 4)
c.setFillColor(INK)
c.setFont("Arial-Bold", 9)
c.drawString(xa + 46, top - 4, "Our home screen")
top -= 16
bottom = shot("before", xb, top, col)
shot("after_home", xa, top, col)
y = bottom - 6
para("A full-screen promo nobody asked for, sponsored games and kids content mixed in "
     "with your apps, and out of the box, viewing tracking (ACR).", cap, xb, y, col)
para("Your apps in one dock, most-used first. A clock and the date. That's it: "
     "no ads, no promos, no tracking, and the home screen has no internet access at all.", cap, xa, y, col)

# Details row
top = bottom - 38
c.setFillColor(INK)
c.setFont("Arial-Bold", 9)
c.drawString(M, top, "The details")
c.setFillColor(FAINT)
c.setFont("Arial", 7.5)
c.drawString(M + 56, top, "everything driven by the normal TV remote")
top -= 9
small = (W - 2 * M - 2 * 12) / 3
details = [
    ("inputs", "Inputs: HDMI 1–4 in a dropdown, styled like the pills."),
    ("drawer", "Other Apps: everything hidden from the dock, as a full page."),
    ("row_end", "Whole tiles only. A faint chevron means more apps that way."),
]
for i, (name, text) in enumerate(details):
    x = M + i * (small + 12)
    b = shot(name, x, top, small)
    para(text, cap, x, b - 5, small)
top = b - 28

# Three columns
c.setStrokeColor(LINE)
c.setLineWidth(0.8)
c.line(M, top, W - M, top)
top -= 12
gap = 16
tw = (W - 2 * M - 2 * gap) / 3
columns = [
    ("What we did", [
        "<b>Debloat:</b> turned off 26 Amazon packages (ads, viewing tracking, telemetry, "
        "shopping, tutorials). Disabled, never deleted.",
        "<b>Ad-blocking DNS</b> (AdGuard) for the whole TV.",
        "<b>New home screen</b> in place of Amazon's; the Home button goes there.",
        "<b>Auto-updates blocked</b>, so Fire OS can't quietly undo it.",
    ]),
    ("How it works", [
        "All done over Wi-Fi from a Mac with <b>ADB</b> (Android Debug Bridge), "
        "Android's built-in developer tool.",
        "The launcher is the open-source <b>dumbtv home</b>: ~1,750 lines of plain Java, "
        "compiled ourselves. We added the dock, whole-tile scrolling, Inputs and Other Apps.",
        "Fire OS won't let you pick a launcher, so a tiny helper notices Amazon's home "
        "screen and swaps ours in within a fraction of a second.",
    ]),
    ("Security audit", [
        "<b>Read the code first</b>, then built it ourselves instead of trusting a download.",
        "<b>Zero permissions.</b> No internet access, so it can't phone home.",
        "The helper <b>can't read the screen</b>; it only sees which app is in front.",
        "<b>Rejected</b> a popular closed-source launcher (asks for the ad ID, paywalled) "
        "and skipped scripts that reboot or uninstall apps.",
    ]),
]
lowest = top
for i, (title, items) in enumerate(columns):
    x = M + i * (tw + gap)
    y = para(title, head, x, top, tw) - 4
    for item in items:
        y = para("•  " + item, body, x, y, tw) - 3.5
    lowest = min(lowest, y)

# Stats strip
top = lowest - 10
sh = 50
c.setFillColor(HexColor("#F3F4F6"))
c.roundRect(M, top - sh, W - 2 * M, sh, 8, stroke=0, fill=1)
stats = [("26", "Amazon packages\nturned off"), ("0", "permissions the\nlauncher asks for"),
         ("45 KB", "the whole\nhome screen app"), ("0", "apps signed out\nalong the way"),
         ("PASS", "pulled the plug:\neverything came back")]
sw = (W - 2 * M) / len(stats)
for i, (num, label) in enumerate(stats):
    cx = M + sw * i + sw / 2
    c.setFillColor(GOOD if num == "PASS" else INK)
    c.setFont("Arial-Bold", 15)
    c.drawCentredString(cx, top - 21, num)
    c.setFillColor(MUTED)
    c.setFont("Arial", 6.8)
    for j, line in enumerate(label.split("\n")):
        c.drawCentredString(cx, top - 32 - j * 8, line)
top -= sh + 14

# How to + durability, side by side
half = (W - 2 * M - 20) / 2
y = para("Try it yourself", head, M, top, half) - 4
steps = [
    "On the TV: <i>Settings › My Fire TV › About</i>, click the device name 7 times, "
    "then turn on <i>Developer Options › ADB debugging</i>.",
    "On a computer: <font face='CourierNew'>adb connect &lt;tv-ip&gt;:5555</font> and accept the prompt on the TV.",
    "Debloat: <font face='CourierNew'>adb shell pm disable-user --user 0 &lt;package&gt;</font> "
    "for each ad, tracking or shopping package you don't want.",
    "Home screen: build the launcher, <font face='CourierNew'>adb install</font> it, and switch on "
    "its helper in Accessibility.",
]
for n, step in enumerate(steps, 1):
    y = para(f"<b>{n}.</b>\u00a0 " + step, body, M, y, half) - 2.5
x2 = M + half + 20
y2 = para("Built to last", head, x2, top, half) - 4
y2 = para("<b>Survives hard reboots.</b> We tested it by pulling the power cord: the new home "
          "screen, the debloat and the ad-blocking all came back on their own.", body, x2, y2, half) - 4
y2 = para("<b>Ready for updates.</b> Automatic Fire OS updates are blocked. If a manual update ever "
          "resets anything, one script (<font face='CourierNew'>reapply.sh</font>) puts it all back "
          "in seconds without touching any app.", body, x2, y2, half) - 4
y2 = para("<b>Fully reversible.</b> <font face='CourierNew'>undo-everything.sh</font> returns the "
          "TV to stock. Every change is logged with its undo command.", body, x2, y2, half)
y = min(y, y2)

# Footer
c.setFillColor(FAINT)
c.setFont("Arial", 6.8)
c.drawString(M, 22, "Built with Claude Code  ·  launcher based on github.com/humblemuzzu/dumbtv (MIT)"
             "  ·  every change logged and reversible")
c.showPage()
c.save()
print("lowest text y:", round(y, 1))
