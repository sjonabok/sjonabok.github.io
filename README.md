# sjonabok.github.io

The Sjónabók gallery website, published at <https://sjonabok.github.io/>.

This repo holds only the website: the Quarto pages, JavaScript, styles and images.
Everything it shows is made from two kinds of submodule:

- `data/`: [sjonabok/data](https://github.com/sjonabok/data), which pins every dataset
  repo (`sjonabok/data-<id>`, one per manuscript or pattern book) at `data/<id>`. Its
  pinned commits are the charts the site publishes.
- `digitiser/`: [sjonabok/digitiser](https://github.com/sjonabok/digitiser), the code that
  reads the patterns and measures them. `make data` runs it on `data/` to make the
  gallery data (`patterns/`, `map/web/`, `_counts.yml`), which is not committed here.

```sh
git clone https://github.com/sjonabok/sjonabok.github.io
make init        # fetch data/, the dataset repos in it, and digitiser/ (never --recursive)
pip install -r requirements.txt
make site        # build the gallery data, then render the site into _site/
make preview     # live preview while editing pages
```

The **Deploy site** Action builds the site on every pull request and publishes it
from `main`. The **Update digitiser and datasets** Action moves the submodules to
the latest main of each repo once a week (or when run by hand) and opens a pull
request.

Charts and new variations by Helga Ingimundardóttir, Háskóli Íslands, CC BY 4.0.
