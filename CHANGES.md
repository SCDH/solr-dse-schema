# Changes

# 0.6.0

- fixes issues #2 and #3, i.e., it makes the `*_hts_LANG` fields work,
  which have the content of `*_htm_LANG`, but HTML tags stripped.

# 0.4.0

- add `icuFolding` filter to german text and html field types. This
  makes Solr handle the long s ſ as users would expect.

## 0.3.0

- all `text_LANG` field types are now multi valued types

## 0.2.0

- add a `html_LANG` field type for every `text_LANG` field type
- add a dynamic `*_htm_LANG` for every dynamic `*_txt_LANG` field
- add a `_html_` with type `html_general` analogously to the field
  `_text_`

## 0.1.0, 0.1.1

- import from Solr schema manager
- add a field type `text_html_ar` for Arabic in HTML
- add a field `html_ar` with that type
