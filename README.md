# dscdemand

**Dynamic Storable–Complementary demand models in Python.**

`dscdemand` estimates forward-looking models of household demand from
household-week panel data. It targets goods that consumers **store** and
goods whose need is created by using a **complementary** product, such as hand
lotion after heavy hand-sanitizer use. Models are fit by nested fixed point
maximum likelihood, allow unobserved household types (EM), and produce the
week-by-week purchase response to a shock.

## How This Supports My Research

My dissertation research asks whether the COVID-19 surge in hand sanitizer
purchases created delayed demand for hand lotion, using Nielsen Consumer Panel
data. This package is the estimation engine for that work: I load the real
panel with `PanelDataset` and run the same `fit` and `shock_response` steps
shown here. The Nielsen data are restricted, so this repository uses a
synthetic panel with the same format. Beyond this project, the same code
applies to other pairs of related products, and the planned storable-only and
complementary-only models will reuse its engine.

## Getting Started

The full workflow from a fresh clone takes about 10 minutes. You need
[git](https://git-scm.com/) and [conda](https://docs.conda.io/en/latest/miniconda.html)
(Miniconda or Anaconda). On Windows, run the commands in the **Anaconda
Prompt**.

**1. Get the code**

```
git clone https://github.com/Yuqing-Liu-1/dscdemand.git
cd dscdemand
```

**2. Install** the environment into the local folder `./.envs` (this also
installs the package) and activate it:

```
make init
conda activate ./.envs
```

`make init` runs `conda env create --prefix ./.envs -f environment.yml`. If
`make` is not installed yet (common on Windows), run that `conda` command
directly; the environment includes `make`, so all later `make` commands work
once it is active. If `conda activate` asks you to run `conda init`, run it
once and open a new terminal.

**3. Check** that everything works (all commands below assume the environment
is active):

```
make check
```

Expected: `All checks passed!` from ruff, then the tests end with
`43 passed`.

**4. Run the demo.** Run `make serve` to open [`demo.ipynb`](demo.ipynb) in
JupyterLab, or open it in VS Code and select the `.envs` environment as the
kernel. Run all cells (about a minute); your results should match the
outputs saved in the notebook.

**5. Read the API documentation:** `make docs`, then open `docs/index.html`.

## Paper and Reflection

- **Paper:** [`paper/paper.md`](paper/paper.md), a JOSS-style manuscript. A
  PDF is built by GitHub Actions on every push that changes `paper/`: open the
  latest **Draft PDF** run in the *Actions* tab and download the `paper`
  artifact.
- **Computational modeling reflection:**
  [`paper/reflections.md`](paper/reflections.md), five paragraphs on the
  analytical, physical, and data-driven parts of the model.
- **Presentation slides:** [`paper/slides.pdf`](paper/slides.pdf), the final
  class presentation; the live demo used [`demo.ipynb`](demo.ipynb).

## Models

| Model | File | Idea | Literature | Status |
|---|---|---|---|---|
| Storable goods | [`storable.py`](dscdemand/models/storable.py) | Stockpiling and consumption from inventory | Erdem, Imai & Keane (2003); Hendel & Nevo (2006) | Planned |
| Complementary goods | [`complementary.py`](dscdemand/models/complementary.py) | Buying one good raises the value of another (tied goods, add-ons) | Hartmann & Nair (2010); Liu, Derdenger & Sun (2018) | Planned |
| Storable + complementary | [`storable_complementary.py`](dscdemand/models/storable_complementary.py) | Upstream purchases build exposure that raises demand for a storable downstream good | This package | **Available** |

All models share one interface (`fit`, `simulate`, `shock_response`) and the
same engine: state construction, Bellman solver, likelihood, and EM.

## Quick Start

```python
from dscdemand import StorableComplementaryModel, load_example, multipliers

dataset = load_example()
model = StorableComplementaryModel(eta=0.6, rho=0.8, unanticipated=("event",))
model.fit(dataset)

model.params_  # utility parameters: spillover (gamma), stockpiling (lam), ...
model.predict_proba()  # predicted purchase probability for every household-week
model.policy()  # probability of buying at each exposure x inventory state
response = model.shock_response(shock=2.0, weeks=26)
multipliers(
    response["response"]
)  # {'gross': 0.090, 'net': 0.075, 'offset_ratio': 0.173}
```

On the example data, recent upstream purchases raise the probability of
buying (`gamma1 > 0`) and inventory lowers it (`lam < 0`). One extra
upstream purchase raises demand for a few weeks; households that bought
early then hold inventory and buy less, offsetting about 17% of the extra
demand. `StorableComplementaryModel(..., n_types=2)` adds unobserved
household types estimated by EM.

To use your own data, map its columns:

```python
from dscdemand import PanelDataset

dataset = PanelDataset(
    df,
    household="hh_id",
    week="week",
    upstream="sanitizer_qty",
    purchase="bought_lotion",
    volume="lotion_oz",
    price="lotion_price",
    covariates=("event",),
)
```

## Data

[`data/synthetic_panel.csv`](data/synthetic_panel.csv) is randomly generated
(300 households x 60 weeks) and contains no real data.

## Commands

| Command | What it does |
|---|---|
| `make help` | List the commands |
| `make init` | Create or update the environment in `./.envs` (installs the package too) |
| `make lint` | Check the code with ruff |
| `make format` | Format the code with ruff |
| `make test` | Run the tests |
| `make check` | `make lint`, then `make test` |
| `make docs` | Build the API documentation into `docs/` (open `docs/index.html`) |
| `make serve` | Open the demo notebook in JupyterLab |
| `make figures` | Rebuild the figures in `paper/figures/` used by `paper/paper.md` |

## Tests

`make test` runs the suite in [`dscdemand/tests/`](dscdemand/tests/); success
ends with `43 passed`. The key tests check that the estimator recovers known
parameters from simulated data and that EM never lowers the likelihood.

## Limitations

- Stock retention rates (`eta`, `rho`) and the discount factor (`beta`) are
  fixed, not estimated.
- States are discretized. Grids built from data shift the intercept and
  attenuate the inventory effect relative to the true model.
- Purchase volume is drawn after the buy decision, not chosen jointly.
- Price and covariates enter current utility only; the continuation value is
  solved at reference values.

## Repository Structure

```
dscdemand/
  data.py            PanelDataset, load_example
  states.py          exposure and inventory stocks, grids, transitions
  bellman.py         value-function iteration
  likelihood.py      NFXP log-likelihood
  em.py              EM for unobserved types
  counterfactual.py  shock response and multipliers
  models/            storable, complementary, storable_complementary
  tests/
data/                synthetic example panel
demo.ipynb           getting-started notebook
paper/               paper, reflection, slides, proposal, figures
environment.yml      conda environment
Makefile             project commands (make help)
pyproject.toml       package metadata, ruff and pytest settings
```

## License

Released under the [MIT License](LICENSE).

## References

- Erdem, T., Imai, S., & Keane, M. P. (2003). Brand and quantity choice
  dynamics under price uncertainty. *Quantitative Marketing and Economics*.
- Hendel, I., & Nevo, A. (2006). Measuring the implications of sales and
  consumer inventory behavior. *Econometrica*.
- Hartmann, W. R., & Nair, H. S. (2010). Retail competition and the dynamics
  of demand for tied goods. *Marketing Science*.
- Rust, J. (1987). Optimal replacement of GMC bus engines. *Econometrica*.
- Arcidiacono, P., & Jones, J. B. (2003). Finite mixture distributions,
  sequential likelihood and the EM algorithm. *Econometrica*.
