SCHEMA := $(wildcard conf/*)

dse.zip: $(SCHEMA)
	cd conf ; \
	zip -r ../$@ *


clean:
	rm -f dse.zip
