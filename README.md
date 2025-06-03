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
- `*_hts_LANG` automatically gets the content from the according
  `*_htm_LANG` field, but HTML tags are stripped and the space is
  normalized (shrinked) before storing. These fields are well suited
  for KWIC.

## Getting started

The simplest way to get the schema is to download the [released zip
file](../../releases). Then, upload it to your Solr instance via the
dashboard or via its [HTTP
API](https://solr.apache.org/guide/solr/latest/configuration-guide/configsets-api.html).

This schema uses Solr
[modules](https://solr.apache.org/guide/solr/latest/configuration-guide/solr-modules.html),
formerly known as contrib. They are not available by default. The
simplest way to make the required modules available is by setting the
`SOLR_MODULES` environment variable before starting up the Solr
instance.

```shell
export SOLR_MODULES=analysis-extras
```

### Solr on Docker

```shell
docker pull solr
```

#### Standalone


For a *standalone* Solr server with one or multiple cores use `docker run` as follows: 

```shell
make docker/configsets/dse

docker run -v "$PWD/docker/solrdata:/var/solr" \
	   -v "$PWD/docker/configsets/dse:/opt/solr/server/solr/configsets/dse" \
	   -p 8983:8983 \
	   -e SOLR_MODULES=analysis-extras \
	   solr bash -c "precreate-core edition /opt/solr/server/solr/configsets/dse; exec solr -f"
```

That should give you a Solr instance under
[localhost:8983](http://localhost:8983) with a core named `edition`
for which the `dse` schema is configured.

If you want more cores simply add `precreate-core edition2
/opt/solr/server/solr/configsets/dse;` clauses.



## Hacking

If you want to hack the schema, clone the repository and use `make` to
build the schema for upload.

```shell
make all
```

### Uploading the schema

You can use make to communicate with a Solr instance through its HTTP
API.

[List config
sets](https://solr.apache.org/guide/solr/latest/configuration-guide/configsets-api.html#configsets-list)
(schemas):

```shell
make ls-configsets
```

[Upload the
schema](https://solr.apache.org/guide/solr/latest/configuration-guide/configsets-api.html#configsets-upload):

```shell
make upload
```

Per default, a running Solr instance at http://localhost:8983 is
assumed. You can change this by setting the `SOLR_HOST` and
`SOLR_PORT` environment variables.


### Contributing

A new release is generated on tags with names matching
`^[0-9]+\.[0-9]+\.[0-9]+`. We use semantic versioning,
`Major.Minor.Bugfix`. The build artifacts are uploaded to the package
registry and linked as release assets.


# Further Reading

- Setting up CORS for development: https://laurenthinoul.com/how-to-enable-cors-in-solr/

