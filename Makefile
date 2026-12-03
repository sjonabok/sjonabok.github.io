# Sjónabók gallery website (Quarto), published at https://sjonabok.github.io/
#
# The charts come from the dataset repos, pinned here as submodules in data/<id>.
# The gallery data (patterns.json, PNGs, chart counts, the manuscript map) is made
# by the digitiser (sjonabok/digitiser, pinned as the submodule digitiser/) from
# those charts, then copied in here before Quarto renders the site.
#
# make init      : fetch the submodules (data/* and digitiser, not digitiser's own data/)
# make data      : build the gallery data with the digitiser into patterns/, _counts.yml, map/web/
# make site      : data + quarto render -> _site/
# make preview   : data + quarto preview
# make clean
DIGITISER = digitiser
DATA = $(CURDIR)/data
DG = $(DIGITISER)/gallery

init:
	git submodule update --init --depth 1

data:
	@test -f data/thjms1105/books/charts.csv || $(MAKE) init
	@test -f $(DIGITISER)/Makefile || $(MAKE) init
	$(MAKE) -C $(DIGITISER) gallery-data counts DATA_DIR=$(DATA)
	rm -rf patterns map/web && mkdir -p map
	cp -r $(DG)/patterns patterns
	cp -r $(DG)/map/web map/web
	cp $(DG)/_counts.yml _counts.yml

site: data
	quarto render
	rm -rf _site/digitiser _site/data   # the submodules are not part of the site

preview: data
	quarto preview

clean:
	rm -rf _site .quarto patterns map _counts.yml

.PHONY: init data site preview clean
