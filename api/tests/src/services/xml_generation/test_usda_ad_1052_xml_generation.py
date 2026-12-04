"""Tests for USDA AD-1052 XML generation.

The form is generated from forms/specs and writes its XML from a mapping shaped like the XML
(xml_mapping.json). There's no hand-written form to compare it with, so the XML is checked
against the XSD and pinned in a snapshot.

XSD Reference: https://apply07.grants.gov/apply/forms/schemas/AD_1052_2_0-V2.0.xsd
"""

from pathlib import Path

import pytest
from lxml import etree as lxml_etree

from src.form_schema.forms import usda_ad_1052_generated
from src.services.xml_generation.models import XMLGenerationRequest
from src.services.xml_generation.service import XMLGenerationService
from src.services.xml_generation.validation.xsd_validator import XSDValidator

_FORM_NS = "http://apply.grants.gov/forms/AD_1052_2_0-V2.0"
_GLOB_LIB_NS = "http://apply.grants.gov/system/GlobalLibrary-V2.0"
_XSD = "AD_1052_2_0-V2.0.xsd"
_SNAPSHOT_PATH = Path(__file__).parent / "snapshots" / "usda_ad_1052_2_0.xml"

# Every question answered, with one U.S. and one foreign place of performance.
_DATA = {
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

# Only the answers the form requires, plus the values Grants.gov fills in on submission.
_REQUIRED_ONLY = {
    "fiscal_year": "2027",
    "certification_type": "State (All State Agencies)",
    "organization_name": "Prairie Grain Cooperative, Inc.",
    "project_name": "NA26NIFA0001",
    "signer": {
        "name": {"first_name": "Jordan", "last_name": "Park"},
        "title": "Chief Financial Officer",
        "signature": "Jordan Park",
        "date_signed": "2026-11-02",
    },
}


def _generate(data: dict) -> str:
    response = XMLGenerationService().generate_xml(
        XMLGenerationRequest(
            application_data=data,
            transform_config=usda_ad_1052_generated.FORM_XML_TRANSFORM_RULES,
        )
    )
    assert response.success, response.error_message
    return response.xml_data


def _find_all(xml: str, path: str) -> list:
    root = lxml_etree.fromstring(xml.encode())
    parts = [
        (
            f"{{{_GLOB_LIB_NS}}}{part[len('globLib:') :]}"
            if part.startswith("globLib:")
            else f"{{{_FORM_NS}}}{part}"
        )
        for part in path.split("/")
    ]
    return root.findall("/".join(parts))


def _text(xml: str, path: str) -> str | None:
    elements = _find_all(xml, path)
    return elements[0].text if elements else None


class TestUSDAAD1052XMLGeneration:
    def test_writes_organization_name_as_agency_name(self):
        assert _text(_generate(_DATA), "AgencyName") == "Lakeside State University"

    def test_writes_certification_type_as_chosen(self):
        assert _text(_generate(_DATA), "CertificationType") == "Single State Agency"

    def test_writes_each_place_of_performance_in_order(self):
        assert [place.text for place in _find_all(_generate(_DATA), "PlaceofPerformance/City")] == [
            "Ames",
            "Guelph",
        ]

    def test_writes_unchecked_workplaces_box_as_no(self):
        data = {**_REQUIRED_ONLY, "workplaces_not_identified": False}
        assert _text(_generate(data), "CheckWorkplaces") == "N: No"

    def test_writes_checked_workplaces_box_as_yes(self):
        assert _text(_generate(_DATA), "CheckWorkplaces") == "Y: Yes"

    def test_writes_signer_name_as_authorized_representative(self):
        xml = _generate(_DATA)
        assert _text(xml, "AuthorizedRepresentative/globLib:FirstName") == "Renee"

    @pytest.mark.parametrize("element", ["PlaceofPerformance", "CheckWorkplaces"])
    def test_leaves_out_unanswered_optional_element(self, element):
        assert _text(_generate(_REQUIRED_ONLY), element) is None


class TestUSDAAD1052XSDValidation:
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


class TestUSDAAD1052Snapshot:
    """Regression snapshot pinning the full generated XML.

    To regenerate after an intentional change, write `_generate(_DATA)` to the snapshot file.
    """

    def test_full_xml_matches_snapshot(self):
        assert _generate(_DATA) == _SNAPSHOT_PATH.read_text()
