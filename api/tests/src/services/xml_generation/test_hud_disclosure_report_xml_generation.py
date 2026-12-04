"""Tests for HUD Applicant/Recipient Disclosure/Update Report XML generation.

The form is generated from forms/specs and writes its XML from a mapping shaped like the XML
(xml_mapping.json). There's no hand-written form to compare it with, so the XML is checked
against the XSD and pinned in a snapshot.

XSD Reference: https://apply07.grants.gov/apply/forms/schemas/HUD_DisclosureUpdateReport_4_0-V4.0.xsd
"""

from pathlib import Path

import pytest
from lxml import etree as lxml_etree

from src.form_schema.forms import hud_disclosure_report_generated
from src.services.xml_generation.models import XMLGenerationRequest
from src.services.xml_generation.models.attachment import AttachmentFile
from src.services.xml_generation.service import XMLGenerationService
from src.services.xml_generation.utils.attachment_mapping import AttachmentInfo
from src.services.xml_generation.validation.xsd_validator import XSDValidator

_FORM_NS = "http://apply.grants.gov/forms/HUD_DisclosureUpdateReport_4_0-V4.0"
_GLOB_LIB_NS = "http://apply.grants.gov/system/GlobalLibrary-V2.0"
_ATT_NS = "http://apply.grants.gov/system/Attachments-V1.0"
_XSD = "HUD_DisclosureUpdateReport_4_0-V4.0.xsd"
_SNAPSHOT_PATH = Path(__file__).parent / "snapshots" / "hud_disclosure_update_report_4_0.xml"

_ASSISTANCE_FILE = "11111111-1111-4111-8111-111111111111"
_PARTIES_FILE = "22222222-2222-4222-8222-222222222222"

_ATTACHMENTS = {
    file_id: AttachmentInfo(
        filename=f"{name}.pdf",
        mime_type="application/pdf",
        file_location=f"{name}.pdf",
        hash_value=AttachmentFile.compute_base64_sha1_from_content(name.encode()),
    )
    for file_id, name in [(_ASSISTANCE_FILE, "assistance"), (_PARTIES_FILE, "parties")]
}

_US_ADDRESS = {
    "street1": "200 Main Street",
    "street2": "Suite 5",
    "city": "Dayton",
    "county": "Montgomery",
    "state": "OH: Ohio",
    "zip_code": "45402",
    "country": "USA: UNITED STATES",
}

# Every question answered, with two sources of other assistance and both kinds of
# interested party.
_DATA = {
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
            },
            {
                "agency_name": "City of Dayton",
                "agency_address": {**_US_ADDRESS, "street1": "101 West Third Street"},
                "type": "Grant",
                "amount": "50000.00",
                "expected_use": "Site work",
            },
        ],
        "additional_information": _ASSISTANCE_FILE,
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
        ],
        "persons": [
            {
                "name": "Okafor, Grace",
                "city": "Dayton",
                "participation_type": "Investor",
                "amount": "60000.00",
                "percent": "4.8",
            }
        ],
        "additional_information": _PARTIES_FILE,
    },
    "signature": "Pat Rivera",
    "date_signed": "2026-11-02",
}

# Only the answers the form requires, plus the values Grants.gov fills in on submission.
_REQUIRED_ONLY = {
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
    "signature": "Pat Rivera",
    "date_signed": "2026-11-02",
}


def _generate(data: dict) -> str:
    response = XMLGenerationService().generate_xml(
        XMLGenerationRequest(
            application_data=data,
            transform_config=hud_disclosure_report_generated.FORM_XML_TRANSFORM_RULES,
            attachment_mapping=_ATTACHMENTS,
        )
    )
    assert response.success, response.error_message
    return response.xml_data


def _find_all(xml: str, path: str) -> list:
    namespaces = {"globLib": _GLOB_LIB_NS, "att": _ATT_NS}
    parts = []
    for part in path.split("/"):
        prefix, _, name = part.rpartition(":")
        parts.append(f"{{{namespaces[prefix] if prefix else _FORM_NS}}}{name}")
    return lxml_etree.fromstring(xml.encode()).findall("/".join(parts))


def _texts(xml: str, path: str) -> list[str | None]:
    return [element.text for element in _find_all(xml, path)]


class TestHUDDisclosureReportXMLGeneration:
    @pytest.mark.parametrize(
        ("path", "file_name"),
        [
            ("OtherGovFunds/AdditionalInfo/att:FileName", "assistance.pdf"),
            ("AdditionalInfo1/att:FileName", "parties.pdf"),
        ],
    )
    def test_writes_attachment(self, path, file_name):
        assert _texts(_generate(_DATA), path) == [file_name]

    def test_writes_each_fund_source_in_order(self):
        assert _texts(
            _generate(_DATA), "OtherGovFunds/FundSources/FundSource/GovernmentAgencyName"
        ) == ["Ohio Housing Finance Agency", "City of Dayton"]

    @pytest.mark.parametrize(
        ("wrapper", "name"),
        [
            ("InterestedParties1", "Miami Valley Builders LLC"),
            ("InterestedParties2", "Okafor, Grace"),
        ],
        ids=["organizations", "persons"],
    )
    def test_writes_interested_parties_in_their_own_list(self, wrapper, name):
        assert _texts(_generate(_DATA), f"{wrapper}/InterestedParty/InterestedPartyOrgName") == [
            name
        ]

    @pytest.mark.parametrize(
        ("data", "expected"), [(_DATA, ["Y: Yes"]), (_REQUIRED_ONLY, ["N: No"])], ids=["yes", "no"]
    )
    def test_writes_threshold_as_yes_or_no(self, data, expected):
        assert _texts(_generate(data), "ThresholdDeterminations/Excess200000Indicator") == expected

    @pytest.mark.parametrize(
        "element", ["OtherGovFunds", "InterestedParties1", "InterestedParties2", "AdditionalInfo1"]
    )
    def test_leaves_out_unanswered_optional_element(self, element):
        assert _find_all(_generate(_REQUIRED_ONLY), element) == []


class TestHUDDisclosureReportXSDValidation:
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


class TestHUDDisclosureReportSnapshot:
    """Regression snapshot pinning the full generated XML.

    To regenerate after an intentional change, write `_generate(_DATA)` to the snapshot file.
    """

    def test_full_xml_matches_snapshot(self):
        assert _generate(_DATA) == _SNAPSHOT_PATH.read_text()
