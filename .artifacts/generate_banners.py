import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps

def create_banner(title, tagline, output_path, icon_path):
    width, height = 3840, 2560

    # 1. Create gradient background (Deep modern travel gradient: #0A1128 -> #1C3144 -> #002B36)
    bg = Image.new("RGBA", (width, height), (15, 23, 42, 255))
    draw = ImageDraw.Draw(bg)

    # Draw vertical smooth gradient
    for y in range(height):
        r = int(10 + (28 - 10) * (y / height))
        g = int(14 + (49 - 14) * (y / height))
        b = int(35 + (80 - 35) * (y / height))
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

    # Add subtle decorative background glow/circles for premium look
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse([width - 1200, -400, width + 1000, 1800], fill=(14, 165, 233, 25)) # soft cyan glow
    glow_draw.ellipse([-500, height - 1200, 1000, height + 500], fill=(99, 102, 241, 30)) # soft indigo glow
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    bg = Image.alpha_composite(bg, glow)

    # 2. Load and prepare App Icon
    icon_size = 900
    try:
        icon = Image.open(icon_path).convert("RGBA")
        icon = icon.resize((icon_size, icon_size), Image.Resampling.LANCZOS)
    except Exception as e:
        print(f"Error loading icon: {e}")
        icon = Image.new("RGBA", (icon_size, icon_size), (59, 130, 246, 255))

    # Create rounded mask for icon
    mask = Image.new("L", (icon_size, icon_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    corner_radius = 200
    mask_draw.rounded_rectangle([0, 0, icon_size, icon_size], radius=corner_radius, fill=255)

    # Put icon on rounded background with drop shadow and frosted card
    card_padding = 60
    card_size = icon_size + card_padding * 2
    card = Image.new("RGBA", (card_size, card_size), (255, 255, 255, 25)) # frosted translucent card

    # Soft shadow for card
    shadow = Image.new("RGBA", (card_size + 100, card_size + 100), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle([50, 50, card_size + 50, card_size + 50], radius=corner_radius + 20, fill=(0, 0, 0, 100))
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))

    # Paste icon onto card
    card.paste(icon, (card_padding, card_padding), icon)

    # Composite shadow, card, and background
    # Layout positioning: Centered horizontal layout or side-by-side
    # Let's place icon on the left, and text on the right (or vertically stacked centered)
    # Actually, a gorgeous centered or balanced horizontal layout:
    # Icon left at x = 600, y = centered
    # Text right starting at x = 1800

    icon_x = 550
    icon_y = (height - card_size) // 2 - 100

    bg.paste(shadow, (icon_x - 50, icon_y - 50), shadow)
    bg.paste(card, (icon_x, icon_y), card)

    # 3. Typography & Text rendering
    # Find suitable system font
    font_paths = [
        "/System/Library/Fonts/SFPro.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/Library/Fonts/Arial.ttf"
    ]

    title_font = None
    tagline_font = None

    for path in font_paths:
        if os.path.exists(path):
            try:
                title_font = ImageFont.truetype(path, 160)
                tagline_font = ImageFont.truetype(path, 75)
                break
            except Exception:
                continue

    if not title_font:
        title_font = ImageFont.load_default()
        tagline_font = ImageFont.load_default()

    text_x = 1750
    text_width = width - text_x - 300

    draw_final = ImageDraw.Draw(bg)

    # Draw App Title
    title_y = icon_y + 120
    draw_final.text((text_x, title_y), title, fill=(255, 255, 255, 255), font=title_font)

    # Draw Tagline (with word wrap support)
    def draw_wrapped_text(draw_obj, text, font, x, y, max_width, fill_color):
        words = text.split()
        lines = []
        current_line = []
        for word in words:
            test_line = " ".join(current_line + [word])
            bbox = font.getbbox(test_line)
            w = bbox[2] - bbox[0]
            if w <= max_width:
                current_line.append(word)
            else:
                if current_line:
                    lines.append(" ".join(current_line))
                    current_line = [word]
                else:
                    lines.append(word)
        if current_line:
            lines.append(" ".join(current_line))

        current_y = y
        line_height = font.size * 1.3
        for line in lines:
            draw_obj.text((x, current_y), line, fill=fill_color, font=font)
            current_y += int(line_height)

    tagline_y = title_y + 220
    draw_wrapped_text(draw_final, tagline, tagline_font, text_x, tagline_y, text_width, (203, 213, 225, 255))

    # Add a subtle category pill / badge above title ("APP STORE PROMOTIONAL ASSET" or "TRAVEL & NAVIGATION")
    badge_font = None
    for path in font_paths:
        if os.path.exists(path):
            try:
                badge_font = ImageFont.truetype(path, 40)
                break
            except Exception:
                continue
    if not badge_font:
        badge_font = ImageFont.load_default()

    badge_text = "TRAVEL & EXPLORATION" if "world" in tagline.lower() or "place" in tagline.lower() else "ПОДОРОЖІ ТА НАВІГАЦІЯ"

    # Draw badge background pill
    badge_bbox = badge_font.getbbox(badge_text)
    bw = badge_bbox[2] - badge_bbox[0] + 50
    bh = badge_bbox[3] - badge_bbox[1] + 30
    bx, by = text_x, title_y - 80

    badge_overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    badge_draw = ImageDraw.Draw(badge_overlay)
    badge_draw.rounded_rectangle([bx, by, bx + bw, by + bh], radius=bh//2, fill=(56, 189, 248, 50))
    bg = Image.alpha_composite(bg, badge_overlay)

    draw_final = ImageDraw.Draw(bg)
    draw_final.text((bx + 25, by + 12), badge_text, fill=(56, 189, 248, 255), font=badge_font)

    # Save final image
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    bg.convert("RGB").save(output_path, "PNG", quality=95)
    print(f"Successfully generated: {output_path}")

if __name__ == "__main__":
    icon_file = "/Users/dmytro/development/iOS/personal/production_projects/Travelling/Travelling/Assets.xcassets/AppIcon.appiconset/icon_travelling_pro-1024.png"

    # English Banner
    create_banner(
        title="Travelling",
        tagline="Your world, in one place. Every trip becomes part of your story.",
        output_path="/Users/dmytro/development/iOS/personal/production_projects/Travelling/.artifacts/AppStore_Header_EN.png",
        icon_path=icon_file
    )

    # Ukrainian Banner
    create_banner(
        title="Подорожі",
        tagline="Ваш світ в одному місці. Кожна подорож стає частиною вашої історії.",
        output_path="/Users/dmytro/development/iOS/personal/production_projects/Travelling/.artifacts/AppStore_Header_EN.png".replace("_EN.png", "_UK.png"),
        icon_path=icon_file
    )
