"""Validate committed browser icons using PNG metadata, without image dependencies."""
from pathlib import Path
import struct
import unittest

ROOT = Path(__file__).resolve().parents[1]

class WebIconTests(unittest.TestCase):
    def test_browser_icon_is_a_crisp_64_pixel_png(self):
        data = (ROOT / 'web/favicon.png').read_bytes()
        self.assertEqual(data[:8], b'\x89PNG\r\n\x1a\n')
        self.assertEqual(struct.unpack('>II', data[16:24]), (64, 64))

    def test_install_icons_have_the_sizes_declared_in_the_manifest(self):
        import json
        manifest = json.loads((ROOT / 'web/manifest.json').read_text(encoding='utf-8'))
        for icon in manifest['icons']:
            with self.subTest(icon=icon['src']):
                data = (ROOT / 'web' / icon['src']).read_bytes()
                self.assertEqual(data[:8], b'\x89PNG\r\n\x1a\n')
                size = tuple(map(int, icon['sizes'].split('x')))
                self.assertEqual(struct.unpack('>II', data[16:24]), size)

if __name__ == '__main__':
    unittest.main()
