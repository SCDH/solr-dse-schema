SOLR_HOST ?= "localhost"
SOLR_PORT ?= "8983"

SCHEMA := $(wildcard conf/*)

all: dse.zip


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

.PHONY: docker/configsets/dse
docker/configsets/dse: dse.zip
	mkdir -p $@
	unzip -d $@ $<

clean:
	rm -f dse.zip
