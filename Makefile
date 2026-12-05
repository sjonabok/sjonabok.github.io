# Sjónabók gallery website (Quarto), published at https://sjonabok.github.io/
#
# The charts come from the dataset repos, pinned together by sjonabok/data, which
# is the submodule data/ here (so each dataset is at data/<id>).
# The gallery data (patterns.json, PNGs, chart counts, the manuscript map) is made
# by the digitiser (sjonabok/digitiser, pinned as the submodule digitiser/) from
# those charts, then copied in here before Quarto renders the site.
#
# make init      : fetch the submodules (data, the dataset repos in it, and digitiser;
#                  never --recursive)
# make data      : build the gallery data with the digitiser into patterns/, _counts.yml, map/web/
# make site      : data + quarto render -> _site/
# make preview   : data + quarto preview
# make clean
# make sync-chrome : copy the shared HÍ theme, consent and Sites menu from the HiDef textíll site
# make references  : rewrite references.bib from the digitiser's book and manuscript lists
DIGITISER = digitiser
DATA = $(CURDIR)/data
DG = $(DIGITISER)/gallery

init:
	git submodule update --init --depth 1
	git -C data submodule update --init --depth 1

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

sync-chrome:
	sh scripts/sync-chrome.sh

references:
	@test -f $(DIGITISER)/books/books.csv || $(MAKE) init
	python3 scripts/references.py $(DIGITISER) > references.bib

clean:
	rm -rf _site .quarto patterns map _counts.yml

.PHONY: init data site preview clean sync-chrome references
