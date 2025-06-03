#!/bin/sh

docker run -v "$PWD/solrdata:/var/solr" -p 8983:8983 -e SOLR_MODULES=analysis-extras solr solr-precreate editions
