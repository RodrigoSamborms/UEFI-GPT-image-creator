from PIL import Image, ImageDraw, ImageFont
import textwrap
import os
import sys


def find_mono_font():
    candidates = [
        'DejaVuSansMono.ttf',
        '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',
        'C:\\Windows\\Fonts\\consola.ttf',
        'C:\\Windows\\Fonts\\DejaVuSansMono.ttf',
    ]
    for p in candidates:
        try:
            if os.path.exists(p):
                return p
        except Exception:
            continue
    return None


def main(argv):
    input_path = argv[1] if len(argv) > 1 else 'build_output.txt'
    output_dir = argv[2] if len(argv) > 2 else 'images'
    output_path = os.path.join(output_dir, 'build_output_wsl.png')

    if not os.path.exists(input_path):
        print(f'Error: {input_path} not found')
        return 2

    with open(input_path, 'r', encoding='utf-8', errors='replace') as f:
        text = f.read()

    # Use a monospaced font if available; fallback to default
    font_path = find_mono_font()
    try:
        if font_path:
            font = ImageFont.truetype(font_path, 14)
        else:
            font = ImageFont.load_default()
    except Exception:
        font = ImageFont.load_default()

    lines = text.splitlines() or ['']
    max_chars = 120
    wrapped = []
    for line in lines:
        if len(line) <= max_chars:
            wrapped.append(line)
        else:
            wrapped.extend(textwrap.wrap(line, max_chars))

    # Measure with fallback for Pillow versions
    dummy_img = Image.new('RGB', (10, 10))
    draw = ImageDraw.Draw(dummy_img)
    try:
        bbox = draw.textbbox((0, 0), 'A', font=font)
        line_height = (bbox[3] - bbox[1]) + 2
    except Exception:
        line_height = font.getsize('A')[1] + 2

    max_width = 0
    for l in wrapped:
        try:
            w = draw.textbbox((0, 0), l, font=font)[2] - draw.textbbox((0, 0), l, font=font)[0]
        except Exception:
            w = font.getsize(l)[0]
        if w > max_width:
            max_width = w

    img_w = max_width + 20
    img_h = line_height * len(wrapped) + 20

    # Sanity clamp
    img_w = max(img_w, 200)
    img_h = max(img_h, 40)

    img = Image.new('RGB', (img_w, img_h), color='white')
    draw = ImageDraw.Draw(img)

    y = 10
    for line in wrapped:
        draw.text((10, y), line, fill='black', font=font)
        y += line_height

    os.makedirs(output_dir, exist_ok=True)
    try:
        img.save(output_path)
    except Exception as e:
        print('Error saving image:', e)
        return 3

    print('Saved', output_path)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
