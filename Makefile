SCHEMA := $(wildcard conf/*)

all: dse.zip


dse.zip: $(SCHEMA)
	cd conf ; \
	zip -r ../$@ *


clean:
	rm -f dse.zip
