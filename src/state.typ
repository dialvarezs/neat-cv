// Global state for theme and author information
#let __st-theme = state("theme")
#let __st-author = state("author")
#let __st-profile-picture = state("profile-picture", none)

// ---- Constants ----
/// Scaling factor to apply to the body font size to obtain the side-content font size.
#let SIDE_CONTENT_FONT_SIZE_SCALE = 0.78
/// Scaling factor to apply to the body font size to obtain the item-pills font size.
#let ITEM_PILLS_FONT_SIZE_SCALE = 0.92
/// Scaling factor to apply to the body font size to obtain the footer font size.
#let FOOTER_FONT_SIZE_SCALE = 0.7
/// Gap between the header (colored block at the top) and body
#let HEADER_BODY_GAP = 6mm
/// Horizontal page margin
#let HORIZONTAL_PAGE_MARGIN = 12mm
/// Vertical page margin
#let VERTICAL_PAGE_MARGIN = 15mm
/// Height of the level bar
#let LEVEL_BAR_HEIGHT = 3pt
/// Width of the left column in an `entry()` or `publication()`
#let ENTRY_LEFT_COLUMN_WIDTH = 5.9em
/// Scaling factor for the date/year left column in entries and publications
#let ENTRY_DATE_FONT_SIZE_SCALE = 0.8
/// Scaling factor for the main content column in entries and publications
#let ENTRY_CONTENT_FONT_SIZE_SCALE = 0.85
/// Width of the thin sidebar variant
#let THIN_SIDE_WIDTH = 1cm

/// User-tunable layout sizes for the CV and letter via the `layout-overrides` parameter.
#let DEFAULT_LAYOUT_SIZES = (
  /// Width of the sidebar in `cv-with-side`
  side-width: 4.3cm,
  /// Bottom padding of the header block (controls header height)
  header-padding: 7mm,
  /// Gap between the header (colored block at the top) and body
  header-body-gap: HEADER_BODY_GAP,
  /// Horizontal page margin
  page-margin-x: HORIZONTAL_PAGE_MARGIN,
  /// Vertical page margin
  page-margin-y: VERTICAL_PAGE_MARGIN,
)

/// Global state holding the merged layout sizes, set by `cv()`.
#let __st-layout-sizes = state("layout-sizes", DEFAULT_LAYOUT_SIZES)


/// Dot separator used between inline items (footer, position list, etc.)
#let DOT_SEPARATOR = box(inset: (x: 0.5em), sym.dot.c)


// ---- Utilities ----
/// Calculate/scale the length of stroke elements, as strokes are visual
/// elements and should have a constant length.
///
/// -> length
#let __stroke_length(x) = x * 1pt

/// Color for secondary text (dates, locations, notes).
///
/// -> color
#let __muted-color(theme) = theme.font-color.lighten(35%)

/// Stroke for the thin decorative lines.
///
/// -> stroke
#let __hairline(theme) = (
  theme.accent-color.lighten(55%) + __stroke_length(0.5)
)
