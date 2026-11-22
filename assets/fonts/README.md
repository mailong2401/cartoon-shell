# Bundled pixel fonts

- **VT323**, by Peter Hull: Retro Pixel's default text face, including Vietnamese.
  Source: https://github.com/google/fonts/tree/main/ofl/vt323
- **Pixelify Sans**, by Stefie Justprince: an optional display face in Fonts.
  Best suited to Latin display text; it does not include all Vietnamese accents.
  Source: https://github.com/google/fonts/tree/main/ofl/pixelifysans

Both use the SIL Open Font License; original licenses are retained next to the
files. `FontService.qml` registers the bundled files with Qt FontLoader, so no
system font installation or network access is needed at runtime. VT323 is the
default because it covers Vietnamese accents.

Language fallback fonts are also bundled from Google Fonts: **Noto Sans
Devanagari**, **Noto Sans Arabic**, **Noto Sans Hebrew** and **Noto Sans Thai**.
Each directory retains the upstream OFL license. `FontService.textFamily()`
selects these faces for their scripts, avoiding unsuccessful system-wide font
searches when showing native language names. Sources:

- https://github.com/google/fonts/tree/main/ofl/notosansdevanagari
- https://github.com/google/fonts/tree/main/ofl/notosansarabic
- https://github.com/google/fonts/tree/main/ofl/notosanshebrew
- https://github.com/google/fonts/tree/main/ofl/notosansthai

Workspace numeral previews also include Noto Sans Bengali, Gurmukhi, Gujarati,
Tamil, Telugu, Kannada, Malayalam, Khmer, Lao and Myanmar. Each comes from its
corresponding `google/fonts/ofl/notosans<lowercase-script>` directory and retains
the upstream OFL license. These fonts preserve every existing numeral option
without repeatedly scanning unsupported system fonts.
