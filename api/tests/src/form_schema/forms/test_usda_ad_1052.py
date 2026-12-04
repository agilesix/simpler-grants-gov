"""Tests for the USDA AD-1052 generated from forms/specs.

There is no hand-written form to compare it with, so these check its JSON Schema directly.
"""

import copy

import pytest

from src.form_schema.jsonschema_validator import validate_json_schema_for_form
from tests.src.form_schema.forms.conftest import validate_max_length, validate_required

# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

_FULL_FORM = {
    "fiscal_year": "2027",
    "certification_type": "Single State Agency",
    "places_of_performance": [
        {
            "street1": "100 Campus Drive",
            "street2": "Building 2",
            "city": "Ames",
            "county": "Story",
            "country": "USA: UNITED STATES",
            "state": "IA: Iowa",
            "zip_code": "50011",
        },
        {
            "street1": "25 Research Road",
            "city": "Guelph",
            "country": "CAN: CANADA",
            "province": "Ontario",
            "zip_code": "N1G 2W1",
        },
    ],
    "workplaces_not_identified": True,
    "organization_name": "Lakeside State University",
    "project_name": "Soil Health Monitoring Network",
    "signer": {
        "name": {
            "prefix": "Dr.",
            "first_name": "Renee",
            "middle_name": "Ann",
            "last_name": "Alvarez",
            "suffix": "PhD",
        },
        "title": "Director, Sponsored Programs",
        "signature": "Renee Alvarez",
        "date_signed": "2026-11-02",
    },
}

# Only the answers the form requires.
_MINIMAL_FORM = {
    "fiscal_year": "2027",
    "certification_type": "State (All State Agencies)",
    "organization_name": "Prairie Grain Cooperative, Inc.",
    "project_name": "NA26NIFA0001",
    "signer": {
        "name": {"first_name": "Jordan", "last_name": "Park"},
        "title": "Chief Financial Officer",
    },
}


def _full_form() -> dict:
    return copy.deepcopy(_FULL_FORM)


def _set(data, path: str, value) -> None:
    *parents, field = [int(part) if part.isdigit() else part for part in path.split(".")]
    for parent in parents:
        data = data[parent]
    data[field] = value


def _json_path(path: str) -> str:
    return "$." + ".".join(
        f"[{part}]" if part.isdigit() else part for part in path.split(".")
    ).replace(".[", "[")


def _issues(data: dict, form) -> list[tuple[str, str]]:
    return [(issue.type, issue.field) for issue in validate_json_schema_for_form(data, form)]


# ---------------------------------------------------------------------------
# Valid form tests
# ---------------------------------------------------------------------------


def test_full_form_is_valid(usda_ad_1052_generated_v2_0):
    validate_required(_full_form(), [], usda_ad_1052_generated_v2_0)


def test_form_without_optional_answers_is_valid(usda_ad_1052_generated_v2_0):
    validate_required(copy.deepcopy(_MINIMAL_FORM), [], usda_ad_1052_generated_v2_0)


# ---------------------------------------------------------------------------
# Required field tests
# ---------------------------------------------------------------------------


def test_empty_form_requires_year_type_organization_project_and_signer(
    usda_ad_1052_generated_v2_0,
):
    expected = [
        "$.fiscal_year",
        "$.certification_type",
        "$.organization_name",
        "$.project_name",
        "$.signer",
    ]
    validate_required({}, expected, usda_ad_1052_generated_v2_0)


def test_signer_requires_name_and_title(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["signer"] = {}
    validate_required(data, ["$.signer.name", "$.signer.title"], usda_ad_1052_generated_v2_0)


def test_signer_name_requires_first_and_last(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["signer"]["name"] = {}
    expected = ["$.signer.name.first_name", "$.signer.name.last_name"]
    validate_required(data, expected, usda_ad_1052_generated_v2_0)


def test_place_requires_street_city_and_country(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["places_of_performance"][1] = {}
    expected = [f"$.places_of_performance[1].{field}" for field in ("street1", "city", "country")]
    validate_required(data, expected, usda_ad_1052_generated_v2_0)


def test_us_place_requires_state_and_zip_code(usda_ad_1052_generated_v2_0):
    data = _full_form()
    place = data["places_of_performance"][0]
    del place["state"]
    del place["zip_code"]
    expected = [
        "$.places_of_performance[0].state",
        "$.places_of_performance[0].zip_code",
    ]
    validate_required(data, expected, usda_ad_1052_generated_v2_0)


# ---------------------------------------------------------------------------
# Field value tests
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("path", "length"),
    [
        ("organization_name", 61),
        ("project_name", 61),
        ("signer.title", 46),
        ("signer.name.first_name", 36),
        ("signer.name.last_name", 61),
        ("places_of_performance.0.street1", 56),
        ("places_of_performance.0.city", 36),
        ("places_of_performance.0.county", 31),
        ("places_of_performance.1.province", 31),
        ("places_of_performance.1.zip_code", 31),
    ],
)
def test_field_rejects_answer_past_max_length(path, length, usda_ad_1052_generated_v2_0):
    data = _full_form()
    _set(data, path, "a" * length)
    validate_max_length(data, [_json_path(path)], usda_ad_1052_generated_v2_0)


def test_places_of_performance_allow_at_most_ten(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["places_of_performance"] = [data["places_of_performance"][1]] * 11
    assert _issues(data, usda_ad_1052_generated_v2_0) == [("maxItems", "$.places_of_performance")]


@pytest.mark.parametrize(
    ("path", "value"),
    [
        ("places_of_performance.0.state", "Iowa"),
        ("places_of_performance.0.country", "United States"),
    ],
)
def test_coded_field_must_be_listed_code(path, value, usda_ad_1052_generated_v2_0):
    data = _full_form()
    _set(data, path, value)
    assert ("enum", _json_path(path)) in _issues(data, usda_ad_1052_generated_v2_0)


def test_workplaces_not_identified_must_be_yes_or_no(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["workplaces_not_identified"] = "Yes"
    assert _issues(data, usda_ad_1052_generated_v2_0) == [("type", "$.workplaces_not_identified")]


def test_date_signed_rejects_non_date(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["signer"]["date_signed"] = "11/02/2026"
    assert _issues(data, usda_ad_1052_generated_v2_0) == [("format", "$.signer.date_signed")]


@pytest.mark.parametrize("year", ["27", "FY27", "20271"])
def test_fiscal_year_must_be_four_digits(year, usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["fiscal_year"] = year
    issues = _issues(data, usda_ad_1052_generated_v2_0)
    assert issues
    assert {field for _, field in issues} == {"$.fiscal_year"}


def test_fiscal_year_rejects_year_zero(usda_ad_1052_generated_v2_0):
    # XSD 1.0's xs:gYear has no year 0000.
    data = _full_form()
    data["fiscal_year"] = "0000"
    assert _issues(data, usda_ad_1052_generated_v2_0) == [("pattern", "$.fiscal_year")]


def test_certification_type_must_be_listed_choice(usda_ad_1052_generated_v2_0):
    data = _full_form()
    data["certification_type"] = "State"
    assert _issues(data, usda_ad_1052_generated_v2_0) == [("enum", "$.certification_type")]
