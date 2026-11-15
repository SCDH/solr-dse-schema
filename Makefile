SOLR_HOST ?= "localhost"
SOLR_PORT ?= "8983"
SOLR_VERSION ?= 9.8.1

SCHEMA := $(wildcard conf/*)

all: dse.zip

.PHONY: all docker/configsets/dse standalone


dse.zip: $(SCHEMA)
	cd conf ; \
	zip -r ../$@ *


ls-configsets:
	curl http://$(SOLR_HOST):$(SOLR_PORT)/solr/admin/configs?action=LIST&omitHeader=true

upload: dse.zip
	curl -X POST \
	--header "Content-Type:application/octet-stream" \
	--data-binary @dse.zip \
	"http://$(SOLR_HOST):$(SOLR_PORT)/solr/admin/configs?action=UPLOAD&name=dse&overwrite=true&cleanup=true"

docker/configsets/dse: dse.zip
	mkdir -p $@
	unzip -o -d $@ $<

standalone: docker/configsets/dse
	chmod a+rwx docker/solrdata
	docker run -v "$(realpath docker/solrdata):/var/solr" \
	-v "$(realpath docker/configsets/dse):/opt/solr/server/solr/configsets/dse" \
	-p 8983:8983 \
	-e SOLR_MODULES=analysis-extras \
	solr:$(SOLR_VERSION) bash -c "precreate-core edition /opt/solr/server/solr/configsets/dse; exec solr -f"


clean:
	rm -f dse.zip
