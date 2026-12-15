---
name: Scholarly Precision
colors:
  surface: '#fbf8fa'
  surface-dim: '#dcd9db'
  surface-bright: '#fbf8fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3f4'
  surface-container: '#f0edef'
  surface-container-high: '#eae7e9'
  surface-container-highest: '#e4e2e3'
  on-surface: '#1b1b1d'
  on-surface-variant: '#45474c'
  inverse-surface: '#303032'
  inverse-on-surface: '#f3f0f2'
  outline: '#75777d'
  outline-variant: '#c5c6cd'
  surface-tint: '#545f73'
  primary: '#091426'
  on-primary: '#ffffff'
  primary-container: '#1e293b'
  on-primary-container: '#8590a6'
  inverse-primary: '#bcc7de'
  secondary: '#505f76'
  on-secondary: '#ffffff'
  secondary-container: '#d0e1fb'
  on-secondary-container: '#54647a'
  tertiary: '#1e1200'
  on-tertiary: '#ffffff'
  tertiary-container: '#35260c'
  on-tertiary-container: '#a38c6a'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d8e3fb'
  primary-fixed-dim: '#bcc7de'
  on-primary-fixed: '#111c2d'
  on-primary-fixed-variant: '#3c475a'
  secondary-fixed: '#d3e4fe'
  secondary-fixed-dim: '#b7c8e1'
  on-secondary-fixed: '#0b1c30'
  on-secondary-fixed-variant: '#38485d'
  tertiary-fixed: '#fadfb8'
  tertiary-fixed-dim: '#ddc39d'
  on-tertiary-fixed: '#271902'
  on-tertiary-fixed-variant: '#564427'
  background: '#fbf8fa'
  on-background: '#1b1b1d'
  surface-variant: '#e4e2e3'
typography:
  headline-large:
    fontFamily: Source Serif 4
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-medium:
    fontFamily: Source Serif 4
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-large:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-medium:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  caption:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  button-label:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
---

## Brand & Style
The brand personality is authoritative, focused, and intellectually rigorous. Designed for researchers and academics, the UI prioritizes clarity of information over decorative elements. 

The design style is **Minimalist-Academic**, utilizing heavy whitespace to reduce cognitive load during complex research tasks. It blends the traditional editorial feel of academic journals with the efficiency of modern SaaS. The emotional response should be one of calm productivity, reliability, and structured thought.

## Colors
The palette is rooted in a "Deep Slate" primary to establish institutional trust. Backgrounds utilize a very soft gray (Cool Gray 50) to distinguish the canvas from white "Surface" cards. Text is kept at near-black for maximum legibility. Success and warning accents are used sparingly for status indicators and validation, ensuring they do not distract from the primary content.

## Typography
The system uses a serif-sans pairing to mirror the experience of reading a formal publication. **Source Serif 4** provides the "Academic" authority for headlines, while **Inter** handles high-density data and functional labels with neutral precision. For mobile readability, headlines use tighter tracking and generous line heights to accommodate multi-line paper titles.

## Layout & Spacing
This design system uses a 4px base unit. The layout follows a fluid grid model for mobile, with a standard 16px side margin. Spacing between related items (like metadata in a list) should use `xs` or `sm`, while structural separation between cards should use `md`. On larger mobile screens, the content is centered with a max-width to maintain the line-length optimal for academic reading.

## Elevation & Depth
Depth is achieved through **Tonal Layers** rather than heavy shadows. The base `background` is slightly tinted, while interactive elements sit on a pure white `surface`. 

- **Low Elevation:** Cards use a 1px border of `#E2E8F0` with no shadow to maintain a flat, modern editorial look.
- **Active State:** On tap or focus, an element may gain a subtle ambient shadow (4px blur, 0.05 opacity) to indicate lift.
- **Dividers:** Use 1px hairlines to separate list items within a card.

## Shapes
The shape language is "Soft" and professional. It avoids the playfulness of fully rounded pill shapes in favor of precise, small-radius corners.
- **Small (4px):** Checkboxes, tags, and small badges.
- **Medium (8px):** Standard buttons, input fields, and TopicInput cards.
- **Large (12px):** Main PaperList containers and modal sheets.

## Components

### TopicInputCard
A white surface card containing a `caption` label for the field title and a large-format `body-large` text area. The card should have a 1px border that shifts to `primary` color on focus.

### StatusCard
A vertical layout component. The top section contains a `caption` status indicator (e.g., "ANALYZING"). Use a small dot icon colored with `success` or `warning` to indicate state. The main content uses `headline-medium`.

### PaperListItem
The core information unit.
- **Header:** `headline-medium` for the title.
- **Metadata:** `body-medium` in `secondary` color for authors/date.
- **Scores:** A horizontal row of `caption` labels with numeric values in bold.
- **Summary:** `body-medium` with a 3-line clamp, expandable via a chevron `IconButton`.

### Buttons
- **ButtonPrimary:** `primary` background, `on-primary` text, `button-label` style. High emphasis.
- **ButtonSecondary:** Transparent background, `primary` border (1px), `primary` text.
- **IconButton:** 40x40px tap target with a 24px icon, using `secondary` color for the glyph.

### Input Fields
Clean underlines or light-gray 1px borders. Use `body-medium` for input text and `caption` for placeholder text.
