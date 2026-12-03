# Project commands. Run them from the repository root with the environment
# active (conda activate ./.envs). `make help` lists them.

ENV = ./.envs
DOC_MODULES = dscdemand dscdemand.data dscdemand.states dscdemand.bellman \
	dscdemand.likelihood dscdemand.em dscdemand.counterfactual dscdemand.models \
	dscdemand.models.storable_complementary dscdemand.models.storable \
	dscdemand.models.complementary

.PHONY: help init lint format test check docs serve figures

help:
	@echo make init    - create or update the conda environment in ./.envs
	@echo make lint    - check the code with ruff
	@echo make format  - format the code with ruff
	@echo make test    - run the tests
	@echo make check   - lint, then test
	@echo make docs    - build the API documentation into docs/
	@echo make serve   - open the demo notebook in JupyterLab
	@echo make figures - rebuild the figures in paper/figures/

init:
	conda env create --prefix $(ENV) -f environment.yml --solver libmamba || \
	conda env update --prefix $(ENV) -f environment.yml --solver libmamba --prune

lint:
	ruff check .

format:
	ruff format .

test:
	pytest

check: lint test

docs:
	pdoc -d numpy -o docs $(DOC_MODULES)

serve:
	jupyter lab demo.ipynb

figures:
	python paper/make_figures.py
