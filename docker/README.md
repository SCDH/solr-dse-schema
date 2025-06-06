# Solr on Docker

Requirements:

Install `docker` and `docker-compose`

The following instructions assume that you are in the root folder of
this repository.

## Standalone

### Prepare docker mounts

First create a folder, where Solr will write data to. Docker will make
it accessible as a volume for Solr.

```shell
mkdir -p docker/solrdata
```

Then create a folder, which provides the schema. It will also be
mounted to the docker container. Unpack your schema in it. We are
using `dse.zip` from the latest [released zip
file](../../../releases).

```shell
mkdir -p docker/configsets/dse
unzip -d docker/configsets/dse dse.zip
```

Your files under the `docker` folder should look similar:

```shell
$ tree docker
docker
├── configsets
│   └── dse
│       ├── configoverlay.json
│       ├── dse.zip
│       ├── lang
│       │   ├── contractions_ca.txt
│       │   ├── contractions_fr.txt
.       .   .
│       │   └── userdict_ja.txt
│       ├── managed-schema.xml
│       ├── protwords.txt
│       ├── solrconfig.xml
│       ├── stopwords.txt
│       ├── synonyms.txt
│       └── zknode.data
└── solrdata
```

You can also put other config sets under `docker/configsets`. They
will be accessible by the folder name.

### Run docker

Now its time to pull the Solr docker image from [docker
   hub](https://hub.docker.com/_/solr?tab=tags):

```shell
docker pull solr
```

For a *standalone* Solr server with one or multiple cores use `docker run` as follows.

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

The two `-v` parameters tell docker to mount the `data` and the
`configsets` folders under the `docker` folder. `-p 8983:8983` is for
making the Solr service that listens on port 8983 available on the
docker host. `-e` sets a environment variables. `solr` is the image
name (so put a version tag on it if you want). In the above case, we
do not use the default entry point of the image, which would have been
the solr binary. Instead we call `bash` inside the container and the
first call the executable `precreate-core`, which creates a Solr core
named `edition` and sets up the `dse` configset (schema) by given its
path (cf. the second `-v ...` parameter). Only after that, we execute
`solr` in the foreground.

If you want more cores simply add `precreate-core CORE_NAME
/opt/solr/server/solr/configsets/dse;` clauses. The path to the
configset is optional. If you leave it, the default configset will be
used for the core. You can also create and manage cores manually in
the dashboard.

If you get an error message like the one below, you have to adjust the
permissions of the `solrdata` directory which is mounted to the docker
image as `/var/solr`: `chmod a+w solrdata`. Note, that the solr
process is run as the `solr` system user, with uid 8983 and gid 8983.

```
Cannot write to /var/solr as 8983:8983
drwxr-xr-x 2 1000 1000 4096 Jun  3 15:20 /var/solr
```

### Index some data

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

### Security

In order to secure your deployment, you have to put a `security.json`
file to `SOLR_HOME/data` [according to the
reference](https://solr.apache.org/guide/solr/latest/deployment-guide/authentication-and-authorization-plugins.html#using-security-json-with-solr),
which is `/var/solr/data` in the
[container](https://solr.apache.org/guide/solr/latest/deployment-guide/docker-faq.html#can-i-use-volumes-with-solr_home).

We provide a [`security.json`](security.json) file which

- allows un-authenticated requests to `/select` and similar API
  endpoints falling under the
  [**read**](https://solr.apache.org/guide/solr/latest/deployment-guide/rule-based-authorization-plugin.html#predefined-permissions)
  permission
- grants **update** permissions to the `update-bot` user, password *SolrRocks*
- grants **all** permissions to the `solr` user, password *SolrRocks*

```shell
cp docker/security.json docker/solrdata/data/
```

For production, you should change the credentials for the `update-bot` and `solr` users.

## Cloud Cluster with Zookeeper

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

If you want to inspect the data that Solr writes to the data volume:

```shell
docker run -v solr-data:/data busybox ll /data
```

# Further Reading

- Running Solr in docker:
  - https://solr.apache.org/guide/solr/latest/deployment-guide/solr-in-docker.html
  - https://github.com/docker-solr/docker-solr/issues/188
