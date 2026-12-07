"""Tests for Disclosure of Lobbying Activities (SF-LLL) XML generation.

The form is generated from forms/specs and writes its XML from a mapping shaped like the XML
(xml_mapping.json). The hand-written form's XML is tested in test_sflll_xml_generation.py;
this checks the generated form's XML against the XSD and pins it in a snapshot.

XSD Reference: https://apply07.grants.gov/apply/forms/schemas/SFLLL_2_0-V2.0.xsd
"""

import copy
from pathlib import Path

import pytest
from lxml import etree as lxml_etree

from src.form_schema.forms import sflll_generated
from src.services.xml_generation.models import XMLGenerationRequest
from src.services.xml_generation.service import XMLGenerationService
from src.services.xml_generation.validation.xsd_validator import XSDValidator

_FORM_NS = "http://apply.grants.gov/forms/SFLLL_2_0-V2.0"
_GLOB_LIB_NS = "http://apply.grants.gov/system/GlobalLibrary-V2.0"
_XSD = "SFLLL_2_0-V2.0.xsd"
_SNAPSHOT_PATH = Path(__file__).parent / "snapshots" / "sflll_2_0_generated.xml"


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
_DATA = {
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
    "individuals_performing_services": [
        {"name": _name(), "address": _address()},
        {"name": {"first_name": "Dana", "last_name": "Whitfield"}},
    ],
    "signer": {
        "name": _name(),
        "title": "Executive Director",
        "telephone": "410-555-0142",
        "signature": "Priya Natarajan",
        "date_signed": "2026-11-02",
    },
}

# Only the answers the form requires, as a prime's initial filing, plus the values Grants.gov
# fills in on submission.
_REQUIRED_ONLY = {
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
    "signer": {
        "name": {"first_name": "Marcus", "last_name": "Lee"},
        "signature": "Marcus Lee",
        "date_signed": "2026-11-02",
    },
}


def _generate(data: dict) -> str:
    response = XMLGenerationService().generate_xml(
        XMLGenerationRequest(
            application_data=data,
            transform_config=sflll_generated.FORM_XML_TRANSFORM_RULES,
        )
    )
    assert response.success, response.error_message
    return response.xml_data


def _root(xml: str):
    return lxml_etree.fromstring(xml.encode())


def _find(xml: str, path: str):
    parts = [
        (
            f"{{{_GLOB_LIB_NS}}}{part[len('globLib:') :]}"
            if part.startswith("globLib:")
            else f"{{{_FORM_NS}}}{part}"
        )
        for part in path.split("/")
    ]
    return _root(xml).find("/".join(parts))


def _text(xml: str, path: str) -> str | None:
    element = _find(xml, path)
    return None if element is None else element.text


def _attribute(xml: str, path: str, name: str) -> str | None:
    element = _root(xml) if path == "." else _find(xml, path)
    return None if element is None else element.get(f"{{{_FORM_NS}}}{name}")


class TestSFLLLGeneratedXMLGeneration:
    @pytest.mark.parametrize(
        ("section", "key", "answer", "path", "code"),
        [
            ("federal_action", "type", "Contract", "FederalActionType", "Contract"),
            ("federal_action", "type", "Grant", "FederalActionType", "Grant"),
            ("federal_action", "type", "Cooperative Agreement", "FederalActionType", "CoopAgree"),
            ("federal_action", "type", "Loan", "FederalActionType", "Loan"),
            ("federal_action", "type", "Loan Guarantee", "FederalActionType", "LoanGuarantee"),
            ("federal_action", "type", "Loan Insurance", "FederalActionType", "LoanInsurance"),
            (
                "federal_action",
                "status",
                "Bid/Offer/Application",
                "FederalActionStatus",
                "BidOffer",
            ),
            ("federal_action", "status", "Initial Award", "FederalActionStatus", "InitialAward"),
            ("federal_action", "status", "Post-Award", "FederalActionStatus", "PostAward"),
            ("report", "type", "Initial Filing", "ReportType", "InitialFiling"),
            ("report", "type", "Material Change", "ReportType", "MaterialChange"),
        ],
    )
    def test_writes_choice_as_xsd_code(self, section, key, answer, path, code):
        data = copy.deepcopy(_DATA)
        data[section][key] = answer
        assert _text(_generate(data), path) == code

    def test_writes_subawardee_as_not_prime(self):
        assert _text(_generate(_DATA), "ReportEntity/ReportEntityIsPrime") == "N: No"

    def test_writes_prime_as_prime(self):
        assert _text(_generate(_REQUIRED_ONLY), "ReportEntity/ReportEntityIsPrime") == "Y: Yes"

    @pytest.mark.parametrize(
        ("path", "name"),
        [("ReportEntity", "ReportEntityType"), ("ReportEntity/Tier", "ReportEntityType")],
    )
    def test_writes_entity_type_attribute(self, path, name):
        assert _attribute(_generate(_DATA), path, name) == "SubAwardee"

    def test_writes_entity_type_element(self):
        xml = _generate(_DATA)
        assert _text(xml, "ReportEntity/ReportingEntity/EntityType") == "SubAwardee"

    def test_writes_prime_entity_type_as_fixed_value(self):
        xml = _generate(_DATA)
        assert _text(xml, "ReportEntity/PrimeIfSubawardee/EntityType") == "Prime"

    def test_writes_each_individual_performing_services(self):
        individuals = _find(_generate(_DATA), "IndividualsPerformingServices")
        assert len(individuals) == 2

    def test_writes_signed_date(self):
        assert _text(_generate(_DATA), "SignatureBlock/SignedDate") == "2026-11-02"

    @pytest.mark.parametrize(
        "element",
        [
            "MaterialChangeSupplement",
            "ReportEntity/Tier",
            "ReportEntity/PrimeIfSubawardee",
            "AwardAmount",
            "SignatureBlock/Title",
        ],
    )
    def test_leaves_out_unanswered_optional_element(self, element):
        assert _find(_generate(_REQUIRED_ONLY), element) is None

    def test_leaves_out_tier_for_subawardee_without_tier(self):
        data = copy.deepcopy(_DATA)
        del data["reporting_entity"]["tier"]
        assert data["reporting_entity"]["entity_type"] == "Subawardee"
        assert _find(_generate(data), "ReportEntity/Tier") is None

    @pytest.mark.parametrize("element", ["ReportEntity/Tier", "ReportEntity/PrimeIfSubawardee"])
    def test_leaves_out_subawardee_answer_for_prime(self, element):
        # Keep the subawardee's tier and prime, as if the filer switched to Prime afterward.
        data = copy.deepcopy(_DATA)
        data["reporting_entity"]["entity_type"] = "Prime"
        assert _find(_generate(data), element) is None

    def test_leaves_out_material_change_for_initial_filing(self):
        data = copy.deepcopy(_DATA)
        data["report"]["type"] = "Initial Filing"
        assert _find(_generate(data), "MaterialChangeSupplement") is None


class TestSFLLLGeneratedXSDValidation:
    @pytest.fixture
    def xsd_validator(self):
        xsd_dir = Path(__file__).parents[4] / "src/services/xml_generation/xsds"
        if not (xsd_dir / _XSD).exists():
            pytest.skip(f"{_XSD} not found. Run 'flask task fetch-xsds'.")
        return XSDValidator(xsd_dir)

    def test_full_form_is_valid(self, xsd_validator):
        result = xsd_validator.validate_xml(_generate(_DATA), xsd_validator.xsd_dir / _XSD)
        assert result["valid"], result["error_message"]

    def test_form_without_optional_answers_is_valid(self, xsd_validator):
        result = xsd_validator.validate_xml(_generate(_REQUIRED_ONLY), xsd_validator.xsd_dir / _XSD)
        assert result["valid"], result["error_message"]


class TestSFLLLGeneratedSnapshot:
    """Regression snapshot pinning the full generated XML.

    To regenerate after an intentional change, write `_generate(_DATA)` to the snapshot file.
    """

    def test_full_xml_matches_snapshot(self):
        assert _generate(_DATA) == _SNAPSHOT_PATH.read_text()
