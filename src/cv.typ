#import "@preview/datify:1.3.0": custom-date-format
#import "state.typ": (
  DEFAULT_LAYOUT_SIZES, DOT_SEPARATOR, FOOTER_FONT_SIZE_SCALE,
  SIDE_CONTENT_FONT_SIZE_SCALE, THIN_SIDE_WIDTH, __hairline, __st-author,
  __st-layout-sizes, __st-profile-picture, __st-theme, __stroke_length,
)
#import "components.typ": __link-defs


// ---- Page label translations ----

#let _page-labels = (
  af: ("Bladsy", "van"),
  ca: ("Pàgina", "de"),
  cs: ("Strana", "z"),
  da: ("Side", "af"),
  de: ("Seite", "von"),
  en: ("Page", "of"),
  es: ("Página", "de"),
  et: ("Leht", "lehest"),
  fi: ("Sivu", "/"),
  fr: ("Page", "sur"),
  hr: ("Stranica", "od"),
  hu: ("Oldal", "/"),
  it: ("Pagina", "di"),
  ja: ("ページ", "/"),
  ko: ("페이지", "/"),
  nl: ("Pagina", "van"),
  no: ("Side", "av"),
  pl: ("Strona", "z"),
  pt: ("Página", "de"),
  ro: ("Pagina", "din"),
  ru: ("Страница", "из"),
  sk: ("Strana", "z"),
  sl: ("Stran", "od"),
  sr: ("Страна", "од"),
  sv: ("Sida", "av"),
  tr: ("Sayfa", "/"),
  uk: ("Сторінка", "з"),
  zh: ("第", "页，共"),
)

// ---- Shared by CV and letter ----

/// Section heading: small caps followed by a thin line.
///
/// -> content
#let __section-heading(
  /// Theme dictionary
  /// -> dictionary
  theme,
  /// Heading element
  /// -> content
  it,
  /// Space above the heading
  /// -> length
  above: 1.35em,
) = block(width: 100%, above: above, below: 0.8em)[
  #text(
    fill: theme.accent-color,
    weight: "regular",
    font: theme.fonts.heading,
    size: 0.92em,
    smallcaps(it.body),
  )
  #box(width: 1fr, line(length: 100%, stroke: __hairline(theme)))
]

/// Whether the profile picture overlaps the header, i.e. there is a picture and
/// `cv-with-side` comes right after the header. Requires context.
///
/// -> boolean
#let __picture-in-header() = {
  let header-end = query(<__neat-cv-header-end>)
  let sides = query(<__neat-cv-side>)
  if (
    __st-profile-picture.final() == none
      or header-end.len() == 0
      or sides.len() == 0
  ) {
    return false
  }
  let end = header-end.first().location().position()
  let side = sides.first().location().position()
  side.page == end.page and calc.abs(side.y - end.y) < 1mm
}

/// Theme, page setup, header and footer shared by `cv` and `letter`.
///
/// -> content
#let __document(
  /// Document title for the PDF metadata
  /// -> string
  title: "",
  /// Text after the author name in the footer
  /// -> string
  footer-label: "",
  author: (:),
  profile-picture: none,
  accent-color: none,
  font-color: none,
  header-color: none,
  date: auto,
  heading-font: none,
  body-font: none,
  body-font-size: none,
  paper-size: none,
  layout-overrides: (:),
  footer-note: none,
  footer: auto,
  body,
) = {
  // Up to 1.x links were direct keys of `author`; fail instead of hiding them
  let old-links = author
    .keys()
    .filter(key => key in __link-defs or key == "custom-links")
  assert(
    old-links.len() == 0,
    message: "Since neat-cv 2.0 these keys go inside `author.links`: "
      + old-links.join(", "),
  )

  let dim = DEFAULT_LAYOUT_SIZES + layout-overrides
  let theme = (
    font-color: font-color,
    accent-color: accent-color,
    header-color: header-color,
    fonts: (heading: heading-font, body: body-font),
  )

  __st-theme.update(theme)
  __st-author.update(author)
  __st-layout-sizes.update(dim)
  __st-profile-picture.update(profile-picture)

  set document(
    title: title,
    author: (
      author.at("firstname", default: "")
        + " "
        + author.at("lastname", default: "")
    ),
  )

  show heading.where(depth: 1): it => __section-heading(theme, it)

  set text(
    font: body-font, // if you see a warning here, your font was not found/loaded
    size: body-font-size,
    weight: "light",
    fill: font-color,
  )

  set page(
    paper: paper-size,
    margin: (x: dim.page-margin-x, y: dim.page-margin-y),
    footer: if footer == auto {
      set align(center)
      set text(
        size: FOOTER_FONT_SIZE_SCALE * 1em,
        fill: font-color.lighten(50%),
      )

      context {
        let footer-items = (
          [#author.firstname #author.lastname #footer-label],
          if date == auto {
            custom-date-format(
              datetime.today(),
              pattern: "MMMM, yyyy",
              lang: text.lang,
            )
          } else {
            date
          },
        )

        if counter(page).final().first() > 1 {
          let page-lang = text.lang.split("-").first()
          let (pg, of) = _page-labels.at(
            page-lang,
            default: _page-labels.at("en"),
          )
          let cur = counter(page).get().first()
          let tot = counter(page).final().first()
          footer-items.push(
            if page-lang == "zh" {
              [第#cur 页，共#tot]
            } else {
              [#pg #cur #of #tot]
            },
          )
        }

        footer-items.join(DOT_SEPARATOR)
      }

      if footer-note != none {
        linebreak()
        footer-note
      }
    } else {
      footer
    },
  )

  set par(spacing: 0.75em)

  // Header
  context block(
    width: 100%,
    fill: header-color,
    outset: (x: dim.page-margin-x, top: dim.page-margin-y),
    inset: (
      // Align the name with the main column when the picture is on its left
      left: if __picture-in-header() {
        dim.side-width + dim.page-margin-x
      } else {
        0pt
      },
      bottom: dim.header-padding,
    ),
    below: 0pt,
  )[
    #set text(fill: white, font: heading-font) // if you see a warning here, your font was not found/loaded

    #text(size: 3em)[
      #text(weight: "light")[#author.firstname]
      #text(weight: "medium")[#author.lastname]
    ]

    #if "position" in author {
      let position = if type(author.position) == array {
        author.position.join(DOT_SEPARATOR)
      } else {
        author.position
      }
      v(-0.75em)
      text(
        fill: white.transparentize(22%),
        weight: "regular",
        smallcaps(
          position,
        ),
      )
    }
  ]

  v(dim.header-body-gap)
  [#metadata(none)<__neat-cv-header-end>]

  body
}


// ---- Main CV Template ----

/// Main CV layout. Sets up theme, fonts, page, and structure.
///
/// -> content
#let cv(
  /// Author information dictionary. Available keys: `firstname`, `lastname`, `email`, `phone`, `address`, `position` (string or array),
  /// `links` (dictionary rendered by `social-links` in the given order: either `website`, `twitter`, `mastodon`, `matrix`, `github`, `gitlab`, `linkedin`,
  /// `researchgate`, `scholar`, `orcid`, `hugging-face`, `kaggle`, `medium`, `dev` or `npm` with a string, or any label with a dictionary
  /// with `url` and `icon` (optional)),
  /// `custom-contact` (array of dictionaries with `icon-name` (optional), `label`, and `url` (optional), rendered by `contact-info`).
  /// -> dictionary
  author: (:),
  /// Profile picture
  /// -> image | none
  profile-picture: none,
  /// Accent color for highlights
  /// -> color
  accent-color: rgb("#408abb"),
  /// Main text color
  /// -> color
  font-color: rgb("#222222"),
  /// Color for header background
  /// -> color
  header-color: luma(50),
  /// Date string for footer
  /// -> string | auto
  date: auto,
  /// Font for headings
  /// -> string
  heading-font: "Fira Sans",
  /// Font(s) for body text
  /// -> array
  body-font: ("Noto Sans", "Roboto"),
  /// Font size for body text
  /// -> length
  body-font-size: 10.5pt,
  /// Paper size
  /// -> string
  paper-size: "us-letter",
  /// Layout overrides. Override any subset of:
  /// - `side-width`
  /// - `header-padding` (header block bottom padding)
  /// - `header-body-gap`
  /// - `page-margin-x`
  /// - `page-margin-y`
  /// -> dictionary
  layout-overrides: (:),
  /// Extra line below the default footer (e.g. a data processing consent)
  /// -> content | none
  footer-note: none,
  /// Optional custom footer
  /// -> content | auto
  footer: auto,
  /// Main content of the CV
  /// -> content
  body,
) = __document(
  title: "Curriculum Vitae",
  footer-label: "CV",
  author: author,
  profile-picture: profile-picture,
  accent-color: accent-color,
  font-color: font-color,
  header-color: header-color,
  date: date,
  heading-font: heading-font,
  body-font: body-font,
  body-font-size: body-font-size,
  paper-size: paper-size,
  layout-overrides: layout-overrides,
  footer-note: footer-note,
  footer: footer,
  body,
)


// ---- CV Layout Sections ----

/// Layout section with a full sidebar. Equivalent to the old global `side()` + body approach.
/// A single call wrapping all content produces the same result as before.
///
/// -> content
#let cv-with-side(
  /// Content for the sidebar
  /// -> content
  side-content,
  /// Main body content
  /// -> content
  body,
) = context {
  let theme = __st-theme.final()
  let dim = __st-layout-sizes.final()
  let side-width = dim.side-width
  let margin-x = dim.page-margin-x
  let profile-picture = __st-profile-picture.final()
  let picture-size = side-width * 0.9
  // Only the first sidebar can overlap the header
  let header-overlap = if (
    __picture-in-header()
      and query(selector(<__neat-cv-side>).before(here())).len() == 0
  ) {
    // Keep the picture inside the page when the header is short
    (
      dim.header-body-gap
        + calc.max(0mm, calc.min(
          picture-size / 2,
          here().position().y - dim.header-body-gap - 8mm,
        ))
    )
  } else {
    0mm
  }

  [#metadata(none)<__neat-cv-side>]

  grid(
    columns: (side-width + (margin-x / 2), auto),
    align: (left, left),
    inset: (col, _) => {
      if col == 0 {
        (right: margin-x / 2)
      } else {
        (left: margin-x / 2)
      }
    },
    {
      set text(size: SIDE_CONTENT_FONT_SIZE_SCALE * 1em)

      show heading.where(depth: 1): it => __section-heading(
        theme,
        it,
        above: 2em,
      )

      if profile-picture != none {
        place(top + center, dy: -header-overlap, box(
          clip: true,
          stroke: white + __stroke_length(2.5),
          radius: 50%,
          width: picture-size,
          height: picture-size,
          {
            set image(width: 100%, height: 100%, fit: "cover")
            profile-picture
          },
        ))
        v(picture-size - header-overlap + 5mm)
      }

      side-content
      v(1fr)
    },
    grid.vline(stroke: __hairline(theme)),
    {
      body
      v(1fr)
    },
  )
}

/// Layout section with a thin decorative sidebar.
/// Use `thin-label` and `thin-metrics` helpers to build the side content.
/// Useful for supplementary sections (publications, appendices, etc.).
///
/// -> content
#let cv-thin-side(
  /// Content for the thin sidebar (use thin-label / thin-metric helpers)
  /// -> content
  side-content,
  /// Main body content
  /// -> content
  body,
) = context {
  let theme = __st-theme.final()
  let margin-x = __st-layout-sizes.final().page-margin-x

  grid(
    columns: (THIN_SIDE_WIDTH, auto),
    align: (top + center, top + left),
    inset: (col, _) => if col == 0 {
      (x: 0pt, y: 4mm)
    } else {
      (left: margin-x / 2, y: 1mm)
    },
    {
      side-content
      v(1fr)
    },
    grid.vline(stroke: __hairline(theme)),
    {
      body
      v(1fr)
    },
  )
}
