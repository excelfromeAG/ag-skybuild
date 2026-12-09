# SkybuildUK Portable Style Sheet & Design Spec

Use [skybuild-theme.css](./skybuild-theme.css) and the tokens below in any external project, dashboard, or HTML artifact to match the SkybuildUK visual identity.

---

## 1. Quick Start in Another Project

Copy `docs/skybuild-theme.css` into your project and link it in `<head>`:

```html
<link rel="stylesheet" href="./skybuild-theme.css" />
```

Or import it in JS/CSS:

```css
@import "./skybuild-theme.css";
```

---

## 2. Color Palette

| Token | Value | Usage |
| :--- | :--- | :--- |
| `--sb-bg-color` | `#0b0f19` | Primary page background (deep navy-slate) |
| `--sb-bg-deep` | `#06080d` | Secondary / alternating section background |
| `--sb-bg-footer` | `#000000` | Footer background |
| `--sb-bg-surface` | `rgba(20, 26, 40, 0.6)` | Glassmorphic card & panel background |
| `--sb-bg-nav` | `rgba(11, 15, 25, 0.85)` | Sticky frosted navigation bar |
| `--sb-text-main` | `#e2e8f0` | Primary body & heading text |
| `--sb-text-muted` | `#94a3b8` | Subheadings, descriptions, secondary text |
| `--sb-primary` | `#3b82f6` | Primary CTA fill & card hover border |
| `--sb-primary-hover` | `#2563eb` | Primary button gradient end & hover |
| `--sb-accent` | `#00f0ff` | Electric cyan highlights, roles, badges |
| `--sb-accent-secondary` | `#38bdf8` | Supporting sky-blue accent |

---

## 3. Typography

- **Display / Headings (`--sb-font-display`):** `'Outfit', 'Space Grotesk', sans-serif` (weights `700`, `900`, line-height `1.2`)
- **Body / UI (`--sb-font-sans`):** `'Inter', system-ui, -apple-system, sans-serif` (weights `300`, `400`, `600`, `800`, line-height `1.6`)
- **Gradient Headline Utility:** `.sb-text-gradient` (`135deg` from `#00f0ff` to `#3b82f6`)

---

## 4. Surfaces, Borders & Motion

- **Glassmorphism:** `backdrop-filter: blur(10px)` on cards (`.sb-card`, `.sb-glass`) and `blur(12px)` on sticky navbars (`.sb-nav`).
- **Borders:** `1px solid rgba(255, 255, 255, 0.05)` on cards/footers; `1px solid rgba(255, 255, 255, 0.1)` on primary buttons; `1px solid rgba(255, 255, 255, 0.2)` on secondary glass buttons.
- **Border Radii:** `16px` (`--sb-radius-md`) for cards/panels, `50px` (`--sb-radius-pill`) for buttons and badges, `4px` (`--sb-radius-sm`) for logos/small media.
- **Hover Physics:**
  - `.sb-card:hover`: `translateY(-10px)` + border shifts to `--sb-primary` (`#3b82f6`).
  - `.sb-btn-primary:hover`: `translateY(-2px)` + glow `0 10px 20px rgba(59, 130, 246, 0.4)`.
  - `.sb-btn-secondary:hover`: `translateY(-2px)` + `rgba(255, 255, 255, 0.1)` background.

---

## 5. Prompt Snippet for Other Projects

Paste this into another project when generating UIs or artifacts:

> Design using the SkybuildUK dark-tech glassmorphism scheme: `#0b0f19` deep navy-slate canvas, `rgba(20, 26, 40, 0.6)` frosted glass cards with `blur(10px)` and `1px solid rgba(255,255,255,0.05)` borders (`16px` radius), `#e2e8f0` primary text, `#94a3b8` muted text, `#3b82f6` primary blue CTAs (`50px` pill radius), and `#00f0ff` electric cyan accents with `Outfit` display headings and `Inter` body text.
