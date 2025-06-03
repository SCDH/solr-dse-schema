# Solr on Docker

Requirements:

1. Install `docker` and `docker-compose`
2. Get the solr docker image from [docker
   hub](https://hub.docker.com/_/solr?tab=tags):
	```shell
	docker pull solr
	```

The following instructions assume that you are in the root folder of
this repository.

## Standalone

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

# Further Reading

- Running Solr in docker:
  - https://solr.apache.org/guide/solr/latest/deployment-guide/solr-in-docker.html
  - https://github.com/docker-solr/docker-solr/issues/188
