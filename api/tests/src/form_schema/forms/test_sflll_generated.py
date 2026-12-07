"""Tests for the Disclosure of Lobbying Activities (SF-LLL) generated from forms/specs.

The hand-written form (test_sflll.py) stores the same answers under other paths, so these
check the generated form's JSON Schema on its own.
"""

import copy

import pytest

from src.form_schema.jsonschema_validator import validate_json_schema_for_form
from tests.src.form_schema.forms.conftest import validate_max_length, validate_required


def _address() -> dict:
    return {
        "street1": "645 Contees Wharf Road",
        "street2": "Building B",
        "city": "Edgewater",
        "state": "MD: Maryland",
        "zip_code": "21037",
    }


def _name() -> dict:
    return {
        "prefix": "Ms.",
        "first_name": "Priya",
        "middle_name": "Anand",
        "last_name": "Natarajan",
        "suffix": "Jr.",
    }


# Every question answered, as a subawardee's material change, plus the signature and date
# Grants.gov fills in on submission.
_FULL_FORM = {
    "federal_action": {"type": "Cooperative Agreement", "status": "Post-Award"},
    "report": {
        "type": "Material Change",
        "material_change": {"year": "2027", "quarter": 2, "last_report_date": "2027-01-15"},
    },
    "reporting_entity": {
        "entity_type": "Subawardee",
        "tier": 1,
        "awardee": {
            "name": "Harbor Analytics LLC",
            "address": _address(),
            "congressional_district": "MD-003",
        },
        "prime": {
            "name": "Chesapeake Research Consortium",
            "address": _address(),
            "congressional_district": "MD-003",
        },
    },
    "federal_agency": "Department of Commerce",
    "federal_program_name": "Coastal Resilience Grants",
    "assistance_listing_number": "11.473",
    "federal_action_number": "NA27NOS4730012",
    "award_amount": "250000.00",
    "lobbying_registrant": {"name": _name(), "address": _address()},
    "individuals_performing_services": [{"name": _name(), "address": _address()}],
    "signer": {
        "name": _name(),
        "title": "Executive Director",
        "telephone": "410-555-0142",
        "signature": "Priya Natarajan",
        "date_signed": "2026-11-02",
    },
}

# Only the answers the form requires, as a prime's initial filing.
_MINIMAL_FORM = {
    "federal_action": {"type": "Grant", "status": "Initial Award"},
    "report": {"type": "Initial Filing"},
    "reporting_entity": {
        "entity_type": "Prime",
        "awardee": {
            "name": "Great Lakes Water Institute",
            "address": {"street1": "300 Lakeshore Drive", "city": "Milwaukee"},
        },
    },
    "federal_agency": "Environmental Protection Agency",
    "lobbying_registrant": {"name": {"first_name": "Dana", "last_name": "Whitfield"}},
    "individuals_performing_services": [{"name": {"first_name": "Dana", "last_name": "Whitfield"}}],
    "signer": {"name": {"first_name": "Marcus", "last_name": "Lee"}},
}


def _full_form() -> dict:
    return copy.deepcopy(_FULL_FORM)


def _issues(data: dict, form) -> list[tuple[str, str]]:
    return [(issue.type, issue.field) for issue in validate_json_schema_for_form(data, form)]


def _set(data: dict, path: str, value) -> None:
    *parents, field = path.split(".")
    target = data
    for parent in parents:
        target = target[int(parent)] if isinstance(target, list) else target[parent]
    target[field] = value


def test_full_form_is_valid(sflll_generated_v2_0):
    validate_required(_full_form(), [], sflll_generated_v2_0)


def test_form_without_optional_answers_is_valid(sflll_generated_v2_0):
    validate_required(copy.deepcopy(_MINIMAL_FORM), [], sflll_generated_v2_0)


def test_empty_form_requires_each_section(sflll_generated_v2_0):
    expected = [
        "$.federal_action",
        "$.report",
        "$.reporting_entity",
        "$.federal_agency",
        "$.lobbying_registrant",
        "$.individuals_performing_services",
        "$.signer",
    ]
    validate_required({}, expected, sflll_generated_v2_0)


def test_material_change_report_requires_change_details(sflll_generated_v2_0):
    data = copy.deepcopy(_MINIMAL_FORM)
    data["report"]["type"] = "Material Change"
    validate_required(data, ["$.report.material_change"], sflll_generated_v2_0)


def test_material_change_requires_year_quarter_and_last_report_date(sflll_generated_v2_0):
    data = _full_form()
    data["report"]["material_change"] = {}
    expected = [
        "$.report.material_change.year",
        "$.report.material_change.quarter",
        "$.report.material_change.last_report_date",
    ]
    validate_required(data, expected, sflll_generated_v2_0)


def test_subawardee_requires_prime(sflll_generated_v2_0):
    data = copy.deepcopy(_MINIMAL_FORM)
    data["reporting_entity"]["entity_type"] = "Subawardee"
    validate_required(data, ["$.reporting_entity.prime"], sflll_generated_v2_0)


def test_address_requires_street_and_city(sflll_generated_v2_0):
    data = _full_form()
    data["reporting_entity"]["awardee"]["address"] = {}
    expected = [
        "$.reporting_entity.awardee.address.street1",
        "$.reporting_entity.awardee.address.city",
    ]
    validate_required(data, expected, sflll_generated_v2_0)


def test_individual_requires_first_and_last_name(sflll_generated_v2_0):
    data = _full_form()
    data["individuals_performing_services"][0]["name"] = {}
    expected = [
        "$.individuals_performing_services[0].name.first_name",
        "$.individuals_performing_services[0].name.last_name",
    ]
    validate_required(data, expected, sflll_generated_v2_0)


def test_individuals_reject_empty_list(sflll_generated_v2_0):
    data = _full_form()
    data["individuals_performing_services"] = []
    assert _issues(data, sflll_generated_v2_0) == [
        ("minItems", "$.individuals_performing_services")
    ]


def test_individuals_reject_eleventh_entry(sflll_generated_v2_0):
    data = _full_form()
    data["individuals_performing_services"] = [
        copy.deepcopy(data["individuals_performing_services"][0]) for _ in range(11)
    ]
    assert _issues(data, sflll_generated_v2_0) == [
        ("maxItems", "$.individuals_performing_services")
    ]


@pytest.mark.parametrize(
    ("path", "length"),
    [
        ("reporting_entity.awardee.name", 61),
        ("reporting_entity.prime.name", 61),
        ("reporting_entity.awardee.address.street1", 56),
        ("reporting_entity.awardee.address.city", 36),
        ("reporting_entity.awardee.address.zip_code", 11),
        ("federal_agency", 41),
        ("federal_program_name", 121),
        ("assistance_listing_number", 16),
        ("federal_action_number", 111),
        ("lobbying_registrant.name.first_name", 36),
        ("lobbying_registrant.name.last_name", 61),
        ("individuals_performing_services.0.name.middle_name", 26),
        ("signer.title", 46),
        ("signer.telephone", 26),
        ("signer.signature", 145),
    ],
)
def test_field_rejects_answer_past_max_length(path, length, sflll_generated_v2_0):
    data = _full_form()
    _set(data, path, "a" * length)
    field = path.replace(".0.", "[0].")
    validate_max_length(data, [f"$.{field}"], sflll_generated_v2_0)


@pytest.mark.parametrize(
    ("path", "value"),
    [
        ("federal_action.type", "CoopAgree"),
        ("federal_action.status", "PostAward"),
        ("report.type", "MaterialChange"),
        ("reporting_entity.entity_type", "SubAwardee"),
        ("reporting_entity.awardee.address.state", "MD"),
    ],
)
def test_choice_rejects_xsd_code(path, value, sflll_generated_v2_0):
    data = _full_form()
    _set(data, path, value)
    assert _issues(data, sflll_generated_v2_0) == [("enum", f"$.{path}")]


@pytest.mark.parametrize("quarter", [0, 5])
def test_material_change_quarter_rejects_value_outside_one_to_four(quarter, sflll_generated_v2_0):
    data = _full_form()
    data["report"]["material_change"]["quarter"] = quarter
    assert _issues(data, sflll_generated_v2_0)[0][1] == "$.report.material_change.quarter"


@pytest.mark.parametrize("year", ["27", "2O27"])
def test_material_change_year_rejects_non_four_digit_year(year, sflll_generated_v2_0):
    data = _full_form()
    data["report"]["material_change"]["year"] = year
    fields = {field for _, field in _issues(data, sflll_generated_v2_0)}
    assert fields == {"$.report.material_change.year"}


@pytest.mark.parametrize("tier", [0, 100])
def test_tier_rejects_value_outside_one_to_ninety_nine(tier, sflll_generated_v2_0):
    data = _full_form()
    data["reporting_entity"]["tier"] = tier
    assert _issues(data, sflll_generated_v2_0)[0][1] == "$.reporting_entity.tier"


@pytest.mark.parametrize("district", ["3", "MD003", "MD-0003"])
def test_congressional_district_rejects_other_format(district, sflll_generated_v2_0):
    data = _full_form()
    data["reporting_entity"]["awardee"]["congressional_district"] = district
    fields = {field for _, field in _issues(data, sflll_generated_v2_0)}
    assert fields == {"$.reporting_entity.awardee.congressional_district"}


@pytest.mark.parametrize("amount", ["250,000", "250000.5", "1234567890123.00"])
def test_award_amount_rejects_other_format(amount, sflll_generated_v2_0):
    data = _full_form()
    data["award_amount"] = amount
    fields = {field for _, field in _issues(data, sflll_generated_v2_0)}
    assert fields == {"$.award_amount"}


def test_last_report_date_rejects_non_date(sflll_generated_v2_0):
    data = _full_form()
    data["report"]["material_change"]["last_report_date"] = "01/15/2027"
    assert _issues(data, sflll_generated_v2_0) == [
        ("format", "$.report.material_change.last_report_date")
    ]


def test_material_change_year_rejects_year_zero(sflll_generated_v2_0):
    # XSD 1.0's xs:gYear has no year 0000.
    data = _full_form()
    data["report"]["material_change"]["year"] = "0000"
    fields = {field for _, field in _issues(data, sflll_generated_v2_0)}
    assert fields == {"$.report.material_change.year"}


@pytest.mark.parametrize("field", ["federal_program_name", "assistance_listing_number"])
def test_assistance_listing_fields_are_pre_populated_and_read_only(field, sflll_generated_v2_0):
    assert "gg_pre_population" in sflll_generated_v2_0.form_rule_schema[field]
    assert sflll_generated_v2_0.form_json_schema["properties"][field]["readOnly"] is True
