"""Tests for the Disclosure of Foreign Relationships generated from forms/specs.

There is no hand-written form to compare it with, so these check its JSON Schema directly.
"""

import copy

import pytest

from src.form_schema.jsonschema_validator import validate_json_schema_for_form
from tests.src.form_schema.forms.conftest import validate_max_length, validate_required

# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

# The questions that ask for details when the answer is Yes. Question 5 asks question 5a
# first, so it's tested on its own.
_YES_NEEDS_DETAILS = [
    "talent_recruitment",
    "foreign_funding",
    "foreign_owned",
    "wholly_foreign_owned",
    "sales_transfers",
    "related_foreign_business",
    "foreign_institution",
]

# Every question answered Yes, with details.
_FULL_FORM = {
    "organization_name": "Harbor Robotics LLC",
    "ein": "987654321",
    "disclosures": {
        **{
            question: {"answer": True, "details": f"Details for {question}."}
            for question in _YES_NEEDS_DETAILS
        },
        "venture_capital": {
            "answer": True,
            "foreign_affiliation": "Unable to determine",
            "details": "Example Ventures LP: 12% ownership, equity investment.",
        },
    },
}

# Nothing to disclose.
_MINIMAL_FORM = {
    "organization_name": "Prairie Sensors, Inc.",
    "ein": "123456789",
    "disclosures": {
        question: {"answer": False} for question in [*_YES_NEEDS_DETAILS, "venture_capital"]
    },
}


def _full_form() -> dict:
    return copy.deepcopy(_FULL_FORM)


def _minimal_form() -> dict:
    return copy.deepcopy(_MINIMAL_FORM)


def _issues(data: dict, form) -> list[tuple[str, str]]:
    return [(issue.type, issue.field) for issue in validate_json_schema_for_form(data, form)]


# ---------------------------------------------------------------------------
# Valid form tests
# ---------------------------------------------------------------------------


def test_full_form_is_valid(foreign_relationships_generated_v1_0):
    validate_required(_full_form(), [], foreign_relationships_generated_v1_0)


def test_form_with_nothing_to_disclose_is_valid(foreign_relationships_generated_v1_0):
    validate_required(_minimal_form(), [], foreign_relationships_generated_v1_0)


def test_venture_capital_without_foreign_affiliation_needs_no_details(
    foreign_relationships_generated_v1_0,
):
    data = _minimal_form()
    data["disclosures"]["venture_capital"] = {"answer": True, "foreign_affiliation": "No"}
    validate_required(data, [], foreign_relationships_generated_v1_0)


# ---------------------------------------------------------------------------
# Required field tests
# ---------------------------------------------------------------------------


def test_empty_form_requires_organization_ein_and_disclosures(
    foreign_relationships_generated_v1_0,
):
    expected = ["$.organization_name", "$.ein", "$.disclosures"]
    validate_required({}, expected, foreign_relationships_generated_v1_0)


def test_disclosures_require_every_answer(foreign_relationships_generated_v1_0):
    data = _full_form()
    data["disclosures"] = {question: {} for question in data["disclosures"]}
    expected = [f"$.disclosures.{question}.answer" for question in data["disclosures"]]
    validate_required(data, expected, foreign_relationships_generated_v1_0)


@pytest.mark.parametrize("question", _YES_NEEDS_DETAILS)
def test_yes_answer_requires_details(question, foreign_relationships_generated_v1_0):
    data = _minimal_form()
    data["disclosures"][question]["answer"] = True
    validate_required(
        data, [f"$.disclosures.{question}.details"], foreign_relationships_generated_v1_0
    )


def test_venture_capital_requires_foreign_affiliation(foreign_relationships_generated_v1_0):
    data = _minimal_form()
    data["disclosures"]["venture_capital"]["answer"] = True
    validate_required(
        data,
        ["$.disclosures.venture_capital.foreign_affiliation"],
        foreign_relationships_generated_v1_0,
    )


@pytest.mark.parametrize("affiliation", ["Yes", "Unable to determine"])
def test_foreign_affiliation_requires_details(affiliation, foreign_relationships_generated_v1_0):
    data = _minimal_form()
    data["disclosures"]["venture_capital"] = {"answer": True, "foreign_affiliation": affiliation}
    validate_required(
        data, ["$.disclosures.venture_capital.details"], foreign_relationships_generated_v1_0
    )


# ---------------------------------------------------------------------------
# Field value tests
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("path", "length"),
    [
        ("organization_name", 61),
        ("ein", 31),
        *[(f"disclosures.{question}.details", 1001) for question in _YES_NEEDS_DETAILS],
        ("disclosures.venture_capital.details", 1001),
    ],
)
def test_field_rejects_answer_past_max_length(path, length, foreign_relationships_generated_v1_0):
    data = _full_form()
    *parents, field = path.split(".")
    target = data
    for parent in parents:
        target = target[parent]
    target[field] = "a" * length
    validate_max_length(data, [f"$.{path}"], foreign_relationships_generated_v1_0)


def test_ein_rejects_answer_under_nine_characters(foreign_relationships_generated_v1_0):
    data = _full_form()
    data["ein"] = "12345678"
    assert _issues(data, foreign_relationships_generated_v1_0) == [("minLength", "$.ein")]


def test_foreign_affiliation_must_be_listed_choice(foreign_relationships_generated_v1_0):
    data = _full_form()
    data["disclosures"]["venture_capital"]["foreign_affiliation"] = "Y: Yes"
    assert ("enum", "$.disclosures.venture_capital.foreign_affiliation") in _issues(
        data, foreign_relationships_generated_v1_0
    )


def test_answer_must_be_yes_or_no(foreign_relationships_generated_v1_0):
    data = _full_form()
    data["disclosures"]["foreign_funding"]["answer"] = "Yes"
    assert ("type", "$.disclosures.foreign_funding.answer") in _issues(
        data, foreign_relationships_generated_v1_0
    )
