"""The generated HUD Applicant/Recipient Disclosure/Update Report's XML mapping against
HUD_DisclosureUpdateReport_4_0-V4.0.xsd.

It has no hand-written twin, so this is the form's only XML record.
"""

from ..harness.form_diff import FormDiff

# GlobalLibrary-V2.0.xsd PercentageDecimalDataType: xs:decimal from 0.00 to 100.00, with two
# decimal places.
PERCENT_TYPE = (
    "Intentional: the form stores the percentage as a string, like its dollar amounts, so no "
    "value is rounded. The string writes to the XML unchanged as a valid decimal."
)
PERCENT_RANGE = (
    "Intentional: the field's pattern allows 0 to 100 with up to two decimal places, which "
    "the parity check can't read from a pattern."
)

DIFF = FormDiff(
    module="hud_disclosure_report_generated",
    differing_rules={
        f"InterestedParties{n}.InterestedParty.InterestedPartyFinancialPct/{keyword}": reason
        for n in (1, 2)
        for keyword, reason in [
            ("type", PERCENT_TYPE),
            ("minimum", PERCENT_RANGE),
            ("maximum", PERCENT_RANGE),
        ]
    },
)
