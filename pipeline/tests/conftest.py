from __future__ import annotations

import pytest
from helpers import Workspace, catalog_data

from passorbit_pipeline.catalog import parse_catalog
from passorbit_pipeline.report import Report


@pytest.fixture
def catalog():
    return parse_catalog(catalog_data())


@pytest.fixture
def report():
    return Report()


@pytest.fixture
def workspace(tmp_path):
    return Workspace(tmp_path)
