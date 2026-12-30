#import "components.typ": contact-info
#import "cv.typ": __document, cv-with-side


/// Cover Letter layout. Takes the same arguments as `cv`, plus the recipient.
///
/// -> content
#let letter(
  /// Author information dictionary. Available keys: `firstname`, `lastname`, `email`, `phone`, `address`, `matrix`, `position` (string or array),
  /// `links` (dictionary rendered by `social-links` in the given order: either `website`, `twitter`, `mastodon`, `github`, `gitlab`, `linkedin`,
  /// `researchgate`, `scholar`, `orcid`, `hugging-face`, `kaggle`, `medium`, `dev` or `npm` with a string, or any label with a dictionary
  /// with `url` and `icon` (optional)),
  /// `custom-contact` (array of dictionaries with `icon-name` (optional), `label`, and `url` (optional), rendered by `contact-info`).
  /// -> dictionary
  author: (:),
  /// Recipient address
  /// -> content
  recipient: [],
  /// Heading for the contact information in the sidebar
  /// -> content
  contact-title: [Contact],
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
  /// Main content of the letter
  /// -> content
  body,
) = {
  show: __document.with(
    title: "Cover Letter",
    footer-label: "Cover Letter",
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
  )

  cv-with-side[
    #heading(outlined: false, contact-title)
    #contact-info()
  ][
    #v(6mm)
    #text(size: 0.9em, recipient)
    #v(1.6em)
    #set par(spacing: 1.2em, justify: true, leading: 0.72em)
    #body
  ]
}
