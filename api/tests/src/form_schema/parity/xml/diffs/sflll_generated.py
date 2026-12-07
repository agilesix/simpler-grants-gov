"""The generated SF-LLL's XML mapping against SFLLL_2_0-V2.0.xsd.

The hand-written twin, sflll, isn't in the XML parity suite.
"""

from ..harness.form_diff import FormDiff

DIFF = FormDiff(
    module="sflll_generated",
    differing_rules={
        # globLib DecimalMin1Max15Places2Type: xs:decimal with up to 15 digits and 2 places.
        "AwardAmount/type": (
            "Intentional: the form stores the award amount as a string, like the question "
            "bank's budget amounts, so no amount is rounded. The string writes to the XML "
            "unchanged as a valid decimal."
        ),
    },
)
