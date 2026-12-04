"""Tests for Disclosure of Foreign Relationships XML generation.

The form is generated from forms/specs and writes its XML from a mapping shaped like the XML
(xml_mapping.json). There's no hand-written form to compare it with, so the XML is checked
against the XSD and pinned in a snapshot.

XSD Reference: https://apply07.grants.gov/apply/forms/schemas/ForeignDisclosure-V1.0.xsd
"""

from pathlib import Path

import pytest
from lxml import etree as lxml_etree

from src.form_schema.forms import foreign_relationships_generated
from src.services.xml_generation.models import XMLGenerationRequest
from src.services.xml_generation.service import XMLGenerationService
from src.services.xml_generation.validation.xsd_validator import XSDValidator

_FORM_NS = "http://apply.grants.gov/forms/ForeignDisclosure-V1.0"
_XSD = "ForeignDisclosure-V1.0.xsd"
_SNAPSHOT_PATH = Path(__file__).parent / "snapshots" / "foreign_disclosure_1_0.xml"

_QUESTIONS = [
    "talent_recruitment",
    "foreign_funding",
    "foreign_owned",
    "wholly_foreign_owned",
    "sales_transfers",
    "related_foreign_business",
    "foreign_institution",
]

# Yes to every question, and unable to determine question 5a.
_DATA = {
    "organization_name": "Harbor Robotics LLC",
    "ein": "987654321",
    "disclosures": {
        **{
            question: {"answer": True, "details": f"Details for {question}."}
            for question in _QUESTIONS
        },
        "venture_capital": {
            "answer": True,
            "foreign_affiliation": "Unable to determine",
            "details": "Example Ventures LP: 12% ownership, equity investment.",
        },
    },
}

# Nothing to disclose, so only the answers the form requires.
_REQUIRED_ONLY = {
    "organization_name": "Prairie Sensors, Inc.",
    "ein": "123456789",
    "disclosures": {question: {"answer": False} for question in [*_QUESTIONS, "venture_capital"]},
}


def _generate(data: dict) -> str:
    response = XMLGenerationService().generate_xml(
        XMLGenerationRequest(
            application_data=data,
            transform_config=foreign_relationships_generated.FORM_XML_TRANSFORM_RULES,
        )
    )
    assert response.success, response.error_message
    return response.xml_data


def _text(xml: str, element: str) -> str | None:
    found = lxml_etree.fromstring(xml.encode()).find(f"{{{_FORM_NS}}}{element}")
    return None if found is None else found.text


class TestForeignRelationshipsXMLGeneration:
    def test_writes_yes_answer_as_yes(self):
        assert _text(_generate(_DATA), "ForeignTalentRecruitment") == "Y: Yes"

    def test_writes_no_answer_as_no(self):
        assert _text(_generate(_REQUIRED_ONLY), "ForeignTalentRecruitment") == "N: No"

    @pytest.mark.parametrize(
        ("affiliation", "expected"),
        [("Yes", "Y: Yes"), ("No", "N: No"), ("Unable to determine", "Unable to determine")],
    )
    def test_writes_foreign_affiliation_as_xsd_code(self, affiliation, expected):
        data = {
            **_REQUIRED_ONLY,
            "disclosures": {
                **_REQUIRED_ONLY["disclosures"],
                "venture_capital": {
                    "answer": True,
                    "foreign_affiliation": affiliation,
                    "details": "Example Ventures LP.",
                },
            },
        }
        assert _text(_generate(data), "ForeignAffiliation") == expected

    @pytest.mark.parametrize(
        "element",
        ["ForeignTalentRecruitmentDetails", "ForeignAffiliation", "ForeignAffiliationDetails"],
    )
    def test_leaves_out_unanswered_optional_element(self, element):
        assert _text(_generate(_REQUIRED_ONLY), element) is None


class TestForeignRelationshipsXSDValidation:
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


class TestForeignRelationshipsSnapshot:
    """Regression snapshot pinning the full generated XML.

    To regenerate after an intentional change, write `_generate(_DATA)` to the snapshot file.
    """

    def test_full_xml_matches_snapshot(self):
        assert _generate(_DATA) == _SNAPSHOT_PATH.read_text()
