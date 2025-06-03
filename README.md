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

First make the `dse` configset, so that it can be mounted to the container.

```shell
make docker/configsets/dse
```
For a *standalone* Solr server with one or multiple cores use `docker run` as follows:

```shell
docker run -v "$PWD/docker/solrdata:/var/solr" \
	   -v "$PWD/docker/configsets/dse:/opt/solr/server/solr/configsets/dse" \
	   -p 8983:8983 \
	   -e SOLR_MODULES=analysis-extras \
	   solr bash -c "precreate-core edition /opt/solr/server/solr/configsets/dse; exec solr -f"
```

That should give you a Solr instance under
[localhost:8983](http://localhost:8983) with a core named `edition`
for which the `dse` schema is configured.

If you want more cores simply add `precreate-core CORE_NAME
/opt/solr/server/solr/configsets/dse;` clauses.

If you get an error message like the one below, you have to adjust the
permissions of the `solrdata` directory which is mounted to the docker
image as `/var/solr`: `chmod a+w solrdata`. Note, that the solr
process is run as the `solr` system user, with uid 8983 and gid 8983.

```
Cannot write to /var/solr as 8983:8983
drwxr-xr-x 2 1000 1000 4096 Jun  3 15:20 /var/solr
```


#### Cloud Cluster with Zookeeper

Running in cloud mode is a bit more complicated. We have to use
`docker compose` for it. A compose file is in the `docker` folder.

We need a volume for storing data, named `solr-data`. For testing
purpose, a temporary file system is suitable. For production, choose
something else.

```shell
docker volume create --opt type=tmpfs --opt device=tmpfs --opt o=uid=8983,gid=8983 solr-data
```

```shell
cd docker
docker-compose up
```
This should bring up the cluster and with the dashboard on [localhost:8983](http://localhost:8983).

Then upload the config set. Simply by `make` and the HTTP API:

```shell
make upload
```

Create a collection (here named `edition`) that uses the `dse` schema:

```shell
curl 'http://localhost:8983/solr/admin/collections?action=CREATE&name=edition&numShards=1&collection.configName=dse'
```

Then index your edition data.

```shell
curl "http://localhost:8983/solr/edition/update?commit=true&overwrite=true" -H "Content-Type: application/json;charset=utf8" --data-binary @MY_DATA.json
```

For testing purpose, we can use a set of TEI example files prepared
for indexing with the `dse` schema:

```shell
wget https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/tei-examples/solr-html.json
curl "http://localhost:8983/solr/edition/update?commit=true&overwrite=true" -H "Content-Type: application/json;charset=utf8" --data-binary @solr-html.json
```

If you want to inspect the data that Solr writes to the data volume:

```shell
docker run -v solr-data:/data busybox ll /data
```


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
- Running Solr in docker:
  - https://solr.apache.org/guide/solr/latest/deployment-guide/solr-in-docker.html
  - https://github.com/docker-solr/docker-solr/issues/188
