import type { FormDiff, Pinned, Recorded } from "../harness/model.ts";
import { ADDRESS_HEADING, conditionalStar, numberInSection } from "./common.ts";

/** The zip code, which the DAT's business rules limit to 10 characters. */
const ZIP_LENGTH: Recorded = {
  category: "upstream",
  reason:
    "The DAT's business rules limit the zip to 10 characters, as SGG's hand-written SF-LLL does. Its length column and the XSD's `AddressDataType` allow 30. The form follows the business rules.",
};

/** A field SGG pre-populates from the opportunity, with the question bank's help. */
const PRE_POPULATED: Recorded = {
  category: "intentional",
  reason:
    "Grants.gov copies this answer from the SF-424. SGG fills it from the opportunity's assistance listing, as the hand-written form does, and shows it read-only with the question bank's help.",
};

/** The congressional district, in the shared question's format. */
const DISTRICT_FORMAT: Recorded = {
  category: "intentional",
  reason:
    "SF-LLL's DAT asks for numeric characters, and globLib:CongressionalDistrictDataType allows any 1 to 6 characters. The form uses the shared congressional district question, whose format (two characters, a hyphen, and three characters, such as CA-005) SGG's hand-written SF-LLL also asks.",
};

/** The reporting entity's type, which fills several XSD elements and attributes. */
const ENTITY_TYPE: Recorded = {
  category: "intentional",
  reason:
    "The form asks the reporting entity's type once. The XML mapping writes it to `ReportEntityIsPrime`, both `ReportEntityType` attributes, and `ReportingEntity/EntityType`, and writes the prime's `EntityType` as the fixed value Prime.",
};

/** A choice the form shows in title case, and the XML mapping writes as the XSD's code. */
const CODES: Recorded = {
  category: "intentional",
  reason:
    "The form shows each choice in title case, as other SGG forms do. The XML mapping's $match writes the XSD's codes.",
};

/** The material change year, an `xs:gYear` the form stores as four digits. */
const YEAR: Recorded = {
  category: "intentional",
  reason:
    "The XSD types the year as `xs:gYear`, which JSON Schema has no format for. The form stores it as a four-digit string, which is a valid `xs:gYear`.",
};

/** The quarter, an `xs:short` enumeration of 1 to 4. */
const QUARTER: Recorded = {
  category: "intentional",
  reason:
    "The XSD lists the quarters 1 to 4 as an enumeration of `xs:short`. The form asks a whole number from 1 to 4, which allows the same values.",
};

/** A numeric limit the DAT writes as a maximum value in its length column. */
const MAX_VALUE: Recorded = {
  category: "intentional",
  reason:
    "The DAT's length column gives the field's largest value, not a length. The form limits the value instead.",
};

/** The award amount, a decimal the form stores as a string like the bank's budget amounts. */
const AMOUNT: Recorded = {
  category: "intentional",
  reason:
    "The XSD's `DecimalMin1Max15Places2Type` is a decimal with up to 15 digits and 2 decimal places. The form uses the question bank's budget amount, a string with up to 12 whole digits and 2 decimal places, so no amount is rounded.",
};

/** A fixed value the XML mapping writes, which the harness's flattening skips. */
const HARNESS_SKIPS: Recorded = {
  category: "gap",
  reason:
    "The XML mapping writes this fixed value, but the harness reads only `$field` and `$attachment` values from the mapping, so it doesn't see it.",
};

/** Item 10b's fields, which the DAT allows once and the XSD repeats. */
const TEN_INDIVIDUALS: Recorded = {
  category: "upstream",
  reason:
    "The DAT allows one Individual Performing Services. The XSD allows 10, and so does the form.",
};

const districtHelp = (source: string): Pinned => ({
  ...DISTRICT_FORMAT,
  plan: "If known, enter the Congressional District as two state characters, a hyphen, and three characters (e.g., CA-005).",
  source,
});

export const DIFF: FormDiff = {
  slug: "disclosure-of-lobbying-activities-sf-lll",
  xml: "xml-mapping",
  wording: {
    help: {
      category: "intentional",
      reason:
        "The form's address and name fields use the same help in every section. The DAT's help names the section's role (Reporting Entity, Lobbying Registrant, Certifying Official) and says when a field is required, which the form shows itself.",
    },
  },
  dat: {
    absentFromPlan: {
      "04-05": ADDRESS_HEADING,
      "05-2": ADDRESS_HEADING,
      "10-a-07": ADDRESS_HEADING,
      "10-b-07": ADDRESS_HEADING,
    },
    differingLabels: {
      "01-0": numberInSection(
        "Type of Federal Action",
        "1. Type of Federal Action",
      ),
      "02-0": numberInSection(
        "Status of Federal Action",
        "2. Status of Federal Action",
      ),
      "03-0": numberInSection("Report Type", "3. Report Type"),
      "04-00": numberInSection(
        "Reporting Entity",
        "4. Name and Address of Reporting Entity",
        "The DAT's label for the Prime or Subawardee choice is item 4's heading, which the form shows as the section's title. The field's label says what it asks.",
      ),
      "05-1": conditionalStar("Name"),
      "05-3": conditionalStar("Street 1"),
      "05-5": conditionalStar("City"),
      "06-0": numberInSection(
        "Federal Department/Agency",
        "6. Federal Department/Agency",
      ),
      "07-0": {
        category: "upstream",
        reason:
          "The DAT stars the Federal program name, but its Required column says No and the XSD makes it optional. The form follows the XSD, so the label has no star. The item number is in the section header, not the question text.",
        plan: "Federal Program Name/Description",
        source: "7. * Federal Program Name/Description",
      },
      "08-0": numberInSection(
        "Federal Action Number, if known",
        "8. Federal Action Number, if known",
      ),
      "09-0": numberInSection(
        "Award Amount, if known",
        "9. Award Amount, if known: $",
        "The DAT's label ends with the dollar sign printed before the paper form's box. The form's help says to enter a dollar amount.",
      ),
      "10-a-08": conditionalStar("Street 1"),
      "10-a-10": conditionalStar("City"),
      "10-b-08": conditionalStar("Street 1"),
      "10-b-10": conditionalStar("City"),
    },
    differingHelp: {
      "04-00": {
        category: "intentional",
        reason:
          "The DAT puts this help on the Prime and SubAwardee option rows, not on the choice. The form shows it under the choice.",
        plan: "Check the appropriate classification of the reporting entity that designates if it is, or expects to be, a prime or subaward recipient.",
        source: null,
      },
      "04-11": districtHelp(
        "If known, the Congressional District of the reporting entity. Should be numeric characters.",
      ),
      "05-8": districtHelp(
        'If the organization filing the report in item 4, checks "Subawardee", enter the Congressional District of the prime Federal recipient, if known. Should be numeric characters.',
      ),
      "07-0": {
        ...PRE_POPULATED,
        plan: "Pre-populated from the application cover sheet.",
        source:
          "Federal Program Name/Description: Federal program name or description for the covered Federal action. Pre-populated from the Application cover sheet.",
      },
      "07-1": {
        ...PRE_POPULATED,
        plan: "Pre-populated from the application cover sheet.",
        source:
          "If known, the full Assistance Listing Number for grants, cooperative agreements, loans and loan commitments. Pre-populated from the Application cover sheet.",
      },
    },
    differingRules: {
      ...Object.fromEntries(
        ["02", "03", "04", "05", "06", "08", "09", "10", "11", "12"].map(
          (row) => [
            `10-b-${row}/maxOccurs`,
            { plan: 10, source: 1, ...TEN_INDIVIDUALS },
          ],
        ),
      ),
      ...Object.fromEntries(
        ["04-10", "05-7", "10-a-12", "10-b-12"].map((row) => [
          `${row}/maxLength`,
          { plan: 10, source: 30, ...ZIP_LENGTH },
        ]),
      ),
      "03-5/maxLength": { plan: null, source: 4, ...MAX_VALUE },
      "04-03/maxLength": { plan: null, source: 99, ...MAX_VALUE },
      "09-0/maxLength": { plan: 15, source: 999999999999.99, ...MAX_VALUE },
    },
  },
  xsd: {
    absentFromPlan: {
      "ReportEntity/PrimeIfSubawardee/EntityType": ENTITY_TYPE,
    },
    differingRules: {
      "ReportType/enumType": { plan: null, source: "ReportDataType", ...CODES },
      "ReportEntity/ReportEntityIsPrime/enumType": {
        plan: null,
        source: "YesNoDataType",
        ...ENTITY_TYPE,
      },
      "MaterialChangeSupplement/MaterialChangeYear/minLength": {
        plan: 4,
        source: null,
        ...YEAR,
      },
      "MaterialChangeSupplement/MaterialChangeYear/maxLength": {
        plan: 4,
        source: null,
        ...YEAR,
      },
      "MaterialChangeSupplement/MaterialChangeYear/pattern": {
        plan: "^[1-9][0-9]{3}$",
        source: null,
        ...YEAR,
      },
      "MaterialChangeSupplement/MaterialChangeQuarter/minimum": {
        plan: 1,
        source: null,
        ...QUARTER,
      },
      "MaterialChangeSupplement/MaterialChangeQuarter/maximum": {
        plan: 4,
        source: null,
        ...QUARTER,
      },
      "ReportEntity/Tier/TierValue/minimum": {
        plan: 1,
        source: 0,
        category: "intentional",
        reason:
          "The XSD allows a tier of 0. The DAT's tiers start at 1 (the first subawardee of the prime), and so does the form.",
      },
      "ReportEntity/ReportingEntity/CongressionalDistrict/minLength": {
        plan: 6,
        source: 1,
        ...DISTRICT_FORMAT,
      },
      "ReportEntity/ReportingEntity/CongressionalDistrict/pattern": {
        plan: "^[A-Z0-9]{2}-[A-Za-z0-9]{3}$",
        source: null,
        ...DISTRICT_FORMAT,
      },
      "ReportEntity/PrimeIfSubawardee/CongressionalDistrict/minLength": {
        plan: 6,
        source: 1,
        ...DISTRICT_FORMAT,
      },
      "ReportEntity/PrimeIfSubawardee/CongressionalDistrict/pattern": {
        plan: "^[A-Z0-9]{2}-[A-Za-z0-9]{3}$",
        source: null,
        ...DISTRICT_FORMAT,
      },
      ...Object.fromEntries(
        [
          "ReportEntity/ReportingEntity",
          "ReportEntity/PrimeIfSubawardee",
          "LobbyingRegistrant",
          "IndividualsPerformingServices/Individual",
        ].map((path) => [
          `${path}/Address/ZipPostalCode/maxLength`,
          { plan: 10, source: 30, ...ZIP_LENGTH },
        ]),
      ),
      "AwardAmount/maxLength": { plan: 15, source: null, ...AMOUNT },
      "AwardAmount/pattern": {
        plan: "^\\d{1,12}([.]\\d{2})?$",
        source: null,
        ...AMOUNT,
      },
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "federal_action.type/enum": {
        plan: [
          "Contract",
          "Grant",
          "Cooperative Agreement",
          "Loan",
          "Loan Guarantee",
          "Loan Insurance",
        ],
        source: [
          "Contract",
          "Grant",
          "CoopAgree",
          "Loan",
          "LoanGuarantee",
          "LoanInsurance",
        ],
        ...CODES,
      },
      "federal_action.status/enum": {
        plan: ["Bid/Offer/Application", "Initial Award", "Post-Award"],
        source: ["BidOffer", "InitialAward", "PostAward"],
        ...CODES,
      },
      "report.type/enum": {
        plan: ["Initial Filing", "Material Change"],
        source: ["MaterialChange", "InitialFiling"],
        ...CODES,
      },
      "report.material_change.quarter/enum": {
        plan: null,
        source: ["1", "2", "3", "4"],
        ...QUARTER,
      },
      "reporting_entity.entity_type/enum": {
        plan: ["Prime", "Subawardee"],
        source: ["Y: Yes", "N: No"],
        ...ENTITY_TYPE,
      },
    },
  },
  xmlMappingVsXsd: {
    absentFromPlan: {
      "ReportEntity/PrimeIfSubawardee/EntityType": HARNESS_SKIPS,
    },
  },
};
