# A Solr Schema for Digital Scholarly Editions

This project provides a Solr schema for digital scholarly editions (DSEs).

Currently supported languages:

```
en_split_tight, en_split, sort, rev, cjk, en, ar, bg, ca, cz, da, de, el, es, et, eu, fa, fi, fr, ga, gl, hi, hu, hy, id, it, ja, ko, lv, nl, no, pt, ro, ru, sv, th, tr
```

For every language, there are name patterns for dynamic fields:

- `*_txt_LANG` makes up a text field for the language `LANG`.
- `*_htm_LANG` makes up a text HTML for the language `LANG`, where
  [HTML tags are
  stripped](https://solr.apache.org/guide/solr/latest/indexing-guide/charfilters.html#solr-htmlstripcharfilterfactory)
  before indexing. After stripping tags, the rest of the pipeline is
  the same as for `*_text_LANG`.

## Getting started

The simplest way to get the schema is to download the [released zip
file](../../releases). Then, upload it to your Solr instance via the
dashboard.

## Hacking

If you want to hack the schema, clone the repository and use `make` to
build the schema for upload.

```shell
make all
```


## Contributing

A new release is generated on tags with names matching
`^[0-9]+\.[0-9]+\.[0-9]+`. We use semantic versioning,
`Major.Minor.Bugfix`. The build artifacts are uploaded to the package
registry and linked as release assets.
