"""Generate browser/PWA icons from the same image used by flutter_launcher_icons.
Run: uv run --with pillow python tool/generate_web_icons.py
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
source = Image.open(ROOT / 'assets/logo-nobg.png').convert('RGBA')
bounds = source.getchannel('A').getbbox()
if bounds is None:
    raise SystemExit('The app logo is fully transparent.')
logo = source.crop(bounds)

for relative, size, maskable in [
    ('favicon.png', 64, False),
    ('icons/Icon-192.png', 192, False),
    ('icons/Icon-512.png', 512, False),
    ('icons/Icon-maskable-192.png', 192, True),
    ('icons/Icon-maskable-512.png', 512, True),
]:
    background = (247, 250, 248, 255) if maskable else (0, 0, 0, 0)
    canvas = Image.new('RGBA', (size, size), background)
    # Maskable artwork stays within the central 80%-diameter safe circle.
    # The source is circular; 72% bounds leave additional antialiasing margin.
    inner = round(size * (0.72 if maskable else 0.90))
    fitted = logo.copy()
    fitted.thumbnail((inner, inner), Image.Resampling.LANCZOS)
    canvas.alpha_composite(fitted, ((size-fitted.width)//2, (size-fitted.height)//2))
    destination = ROOT / 'web' / relative
    destination.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(destination, format='PNG', optimize=True)
    print(f'{relative}: {size}x{size}')
