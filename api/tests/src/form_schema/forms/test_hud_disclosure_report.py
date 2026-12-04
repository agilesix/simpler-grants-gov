"""Tests for the HUD Applicant/Recipient Disclosure/Update Report generated from forms/specs.

There is no hand-written form to compare it with, so these check its JSON Schema directly.
"""

import copy

import pytest

from src.form_schema.jsonschema_validator import validate_json_schema_for_form
from tests.src.form_schema.forms.conftest import validate_max_length, validate_required

# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

_US_ADDRESS = {
    "street1": "200 Main Street",
    "street2": "Suite 5",
    "city": "Dayton",
    "county": "Montgomery",
    "state": "OH: Ohio",
    "zip_code": "45402",
    "country": "USA: UNITED STATES",
}

# Every question answered, with the most other assistance and interested parties allowed.
_FULL_FORM = {
    "report_type": "INITIAL",
    "applicant": {
        "uei": "ABCDEFGHJKLM",
        "name": "Riverside Housing Authority",
        "address": _US_ADDRESS,
        "phone": "937-555-0100",
        "ein": "311234567",
    },
    "project": {
        "program_name": "HOME Investment Partnerships Program",
        "requested_amount": "1250000.00",
        "name": "Riverfront Apartments",
        "address": {**_US_ADDRESS, "street1": "10 River Road"},
    },
    "thresholds": {"specific_project": True, "exceeds200000": True},
    "other_government_assistance": {
        "sources": [
            {
                "agency_name": "Ohio Housing Finance Agency",
                "agency_address": {**_US_ADDRESS, "city": "Columbus", "zip_code": "43215"},
                "type": "Tax credit",
                "amount": "800000.00",
                "expected_use": "Total structure",
            }
        ]
        * 2,
        "additional_information": "11111111-1111-4111-8111-111111111111",
    },
    "interested_parties": {
        "organizations": [
            {
                "name": "Miami Valley Builders LLC",
                "uei": "MNPQRSTUVWXY",
                "participation_type": "Contractor",
                "amount": "900000.00",
                "percent": "72",
            }
        ]
        * 5,
        "persons": [
            {
                "name": "Okafor, Grace",
                "city": "Dayton",
                "participation_type": "Investor",
                "amount": "60000.00",
                "percent": "4.8",
            }
        ]
        * 5,
        "additional_information": "22222222-2222-4222-8222-222222222222",
    },
    "signature": "Pat Rivera",
    "date_signed": "2026-11-02",
}

# Only the answers the form requires, from an applicant below both thresholds.
_MINIMAL_FORM = {
    "report_type": "UPDATE",
    "applicant": {
        "uei": "ABCDEFGHJKLM",
        "name": "Riverside Housing Authority",
        "address": {"street1": "1 Rue Example", "city": "Montreal", "country": "CAN: CANADA"},
        "phone": "937-555-0100",
    },
    "project": {
        "program_name": "HOME Investment Partnerships Program",
        "requested_amount": "150000.00",
        "name": "Riverfront Apartments",
        "address": _US_ADDRESS,
    },
    "thresholds": {"specific_project": False, "exceeds200000": False},
}


_LISTS = [
    ("other_government_assistance", "sources"),
    ("interested_parties", "organizations"),
    ("interested_parties", "persons"),
]


def _full_form() -> dict:
    data = copy.deepcopy(_FULL_FORM)
    # Each list repeats one entry, and deepcopy keeps the repeats shared, so copy each
    # entry to let a test change one.
    for section, key in _LISTS:
        data[section][key] = [copy.deepcopy(entry) for entry in data[section][key]]
    return data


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


def test_full_form_is_valid(hud_disclosure_report_generated_v4_0):
    validate_required(_full_form(), [], hud_disclosure_report_generated_v4_0)


def test_form_without_optional_answers_is_valid(hud_disclosure_report_generated_v4_0):
    validate_required(copy.deepcopy(_MINIMAL_FORM), [], hud_disclosure_report_generated_v4_0)


# ---------------------------------------------------------------------------
# Required field tests
# ---------------------------------------------------------------------------


def test_empty_form_requires_every_part_but_assistance_and_parties(
    hud_disclosure_report_generated_v4_0,
):
    expected = ["$.report_type", "$.applicant", "$.project", "$.thresholds"]
    validate_required({}, expected, hud_disclosure_report_generated_v4_0)


@pytest.mark.parametrize(
    ("section", "expected"),
    [
        ("applicant", ["uei", "name", "address", "phone"]),
        ("project", ["program_name", "requested_amount", "name", "address"]),
        ("thresholds", ["specific_project", "exceeds200000"]),
    ],
)
def test_empty_section_requires_its_fields(section, expected, hud_disclosure_report_generated_v4_0):
    data = {**_full_form(), section: {}}
    validate_required(
        data, [f"$.{section}.{field}" for field in expected], hud_disclosure_report_generated_v4_0
    )


@pytest.mark.parametrize(
    ("entry", "expected"),
    [
        (
            "other_government_assistance.sources.0",
            ["agency_name", "agency_address", "type", "amount", "expected_use"],
        ),
        (
            "interested_parties.organizations.0",
            ["name", "participation_type", "amount", "percent"],
        ),
        ("interested_parties.persons.0", ["name", "participation_type", "amount", "percent"]),
    ],
)
def test_empty_list_entry_requires_its_fields(
    entry, expected, hud_disclosure_report_generated_v4_0
):
    data = _full_form()
    _set(data, entry, {})
    validate_required(
        data,
        [f"{_json_path(entry)}.{field}" for field in expected],
        hud_disclosure_report_generated_v4_0,
    )


def test_us_address_requires_state_and_zip_code(hud_disclosure_report_generated_v4_0):
    data = _full_form()
    address = data["applicant"]["address"]
    del address["state"]
    del address["zip_code"]
    expected = ["$.applicant.address.state", "$.applicant.address.zip_code"]
    validate_required(data, expected, hud_disclosure_report_generated_v4_0)


# ---------------------------------------------------------------------------
# Field value tests
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("path", "length"),
    [
        ("applicant.name", 61),
        ("applicant.phone", 26),
        ("applicant.ein", 31),
        ("project.program_name", 121),
        ("project.name", 61),
        ("other_government_assistance.sources.0.type", 16),
        ("other_government_assistance.sources.0.expected_use", 81),
        ("interested_parties.organizations.0.name", 31),
        ("interested_parties.organizations.0.participation_type", 121),
        ("interested_parties.persons.0.name", 31),
        ("interested_parties.persons.0.city", 36),
    ],
)
def test_field_rejects_answer_past_max_length(path, length, hud_disclosure_report_generated_v4_0):
    data = _full_form()
    _set(data, path, "a" * length)
    validate_max_length(data, [_json_path(path)], hud_disclosure_report_generated_v4_0)


@pytest.mark.parametrize(
    ("path", "most"),
    [
        ("other_government_assistance.sources", 2),
        ("interested_parties.organizations", 5),
        ("interested_parties.persons", 5),
    ],
)
def test_list_rejects_entries_past_its_limit(path, most, hud_disclosure_report_generated_v4_0):
    data = _full_form()
    entries = data
    for part in path.split("."):
        entries = entries[part]
    entries.append(entries[0])
    assert len(entries) == most + 1
    assert _issues(data, hud_disclosure_report_generated_v4_0) == [("maxItems", f"$.{path}")]


@pytest.mark.parametrize("percent", ["0", "4.8", "72.25", "100", "100.00"])
def test_percent_accepts_zero_to_one_hundred(percent, hud_disclosure_report_generated_v4_0):
    data = _full_form()
    data["interested_parties"]["persons"][0]["percent"] = percent
    validate_required(data, [], hud_disclosure_report_generated_v4_0)


@pytest.mark.parametrize("percent", ["100.01", "101", "4.875", "-5", "five"])
def test_percent_rejects_value_outside_zero_to_one_hundred(
    percent, hud_disclosure_report_generated_v4_0
):
    data = _full_form()
    data["interested_parties"]["persons"][0]["percent"] = percent
    assert ("pattern", "$.interested_parties.persons[0].percent") in _issues(
        data, hud_disclosure_report_generated_v4_0
    )


@pytest.mark.parametrize("amount", ["1,250,000", "12.5", "$100"])
def test_amount_must_be_dollars_and_optional_cents(amount, hud_disclosure_report_generated_v4_0):
    data = _full_form()
    data["project"]["requested_amount"] = amount
    assert ("pattern", "$.project.requested_amount") in _issues(
        data, hud_disclosure_report_generated_v4_0
    )


def test_report_type_must_be_initial_or_update(hud_disclosure_report_generated_v4_0):
    data = _full_form()
    data["report_type"] = "Initial"
    assert _issues(data, hud_disclosure_report_generated_v4_0) == [("enum", "$.report_type")]


@pytest.mark.parametrize("uei", ["ABCDEFGHJKL", "ABCDEFGHJKLMN"])
def test_interested_organization_uei_must_be_twelve_characters(
    uei, hud_disclosure_report_generated_v4_0
):
    data = _full_form()
    data["interested_parties"]["organizations"][0]["uei"] = uei
    issues = _issues(data, hud_disclosure_report_generated_v4_0)
    assert issues
    assert {field for _, field in issues} == {"$.interested_parties.organizations[0].uei"}


def test_attachment_must_be_file_id(hud_disclosure_report_generated_v4_0):
    data = _full_form()
    data["interested_parties"]["additional_information"] = "parties.pdf"
    assert _issues(data, hud_disclosure_report_generated_v4_0) == [
        ("format", "$.interested_parties.additional_information")
    ]
