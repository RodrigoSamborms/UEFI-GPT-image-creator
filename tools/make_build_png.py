from PIL import Image, ImageDraw, ImageFont
import textwrap
import os

# Paths (assume script runs from repo root)
input_path = 'build_output.txt'
output_dir = 'images'
output_path = os.path.join(output_dir, 'build_output_wsl.png')

if not os.path.exists(input_path):
    print(f'Error: {input_path} not found')
    raise SystemExit(1)

with open(input_path, 'r', encoding='utf-8', errors='replace') as f:
    text = f.read()


# Use a monospaced font if available; fallback to default
try:
    font = ImageFont.truetype('DejaVuSansMono.ttf', 14)
except Exception:
    font = ImageFont.load_default()

lines = text.splitlines()
# Wrap long lines to fit a reasonable width
max_chars = 120
wrapped = []
for line in lines:
    if len(line) <= max_chars:
        wrapped.append(line)
    else:
        wrapped.extend(textwrap.wrap(line, max_chars))

# Compute line height and image width using ImageDraw
dummy_img = Image.new('RGB', (10, 10))
draw = ImageDraw.Draw(dummy_img)
line_heights = [draw.textbbox((0,0), 'A', font=font)[3] - draw.textbbox((0,0), 'A', font=font)[1] for _ in (1,)]
line_height = line_heights[0] + 2
img_w = max(draw.textbbox((0,0), l, font=font)[2] - draw.textbbox((0,0), l, font=font)[0] for l in wrapped) + 20
img_h = line_height * len(wrapped) + 20
img = Image.new('RGB', (img_w, img_h), color='white')
draw = ImageDraw.Draw(img)

y = 10
for line in wrapped:
    draw.text((10, y), line, fill='black', font=font)
    y += line_height

os.makedirs(output_dir, exist_ok=True)
img.save(output_path)
print('Saved', output_path)
