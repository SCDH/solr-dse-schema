# A Solr Schema for Digital Scholarly Editions

This project provides a Solr schema for digital scholarly editions (DSEs).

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
