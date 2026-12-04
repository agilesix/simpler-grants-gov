import type { FormDiff, Pinned, Recorded } from "../harness/model.ts";
import { FORWARD_POPULATED } from "./attestation.ts";
import {
  conditionalStar,
  ENTRY_OCCURRENCES,
  entryStar,
  SHARED_HELP,
  standardLabel,
} from "./common.ts";

const SF424 = "This item is pre-populated with data from the SF-424 form.";

/** Help for an answer Grants.gov copies from the SF-424, pinned word for word. */
const forwardPopulated = (plan: string, rest: string): Pinned => ({
  ...FORWARD_POPULATED,
  plan,
  source: `${SF424} ${rest}`,
});

/** The bank address's help, where the DAT words each field for the address it's in. */
const addressHelp = (
  row: string,
  sources: Record<string, string>,
): Record<string, Pinned> => {
  const plan: Record<string, string> = {
    a: "Enter the first line of the street address.",
    b: "Enter the second line of the street address.",
    c: "Enter the city.",
    d: "Enter the county or parish.",
    e: "Select the state. This field is required if the country is the United States.",
    f: "Enter the zip / postal code. This field is required if the country is the United States.",
    g: "Select the country.",
  };
  return Object.fromEntries(
    Object.entries(sources).map(([letter, source]) => [
      `${row}${letter}`,
      { ...SHARED_HELP, plan: plan[letter], source },
    ]),
  );
};

/** The bank address's labels, where the DAT writes them without spaces or with stars. */
const addressLabels = (
  row: string,
  starred: boolean,
): Record<string, Pinned> => {
  return {
    [`${row}a`]: starred
      ? entryStar("Street 1", "Street1")
      : standardLabel("Street 1", "Street1"),
    [`${row}b`]: standardLabel("Street 2", "Street2"),
    ...(starred ? { [`${row}c`]: entryStar("City") } : {}),
    [`${row}d`]: standardLabel("County/Parish", "County"),
    [`${row}e`]: conditionalStar("State"),
    [`${row}f`]: conditionalStar("Zip / Postal Code", "Zip Code"),
    ...(starred ? { [`${row}g`]: entryStar("Country") } : {}),
  };
};

const ATTACHMENT_LABEL: Recorded = {
  category: "intentional",
  reason:
    "The DAT labels the attachment with the paper form's note to use additional pages. The form names what the file holds, and its help says what to attach.",
};

const RADIO_HELP: Recorded = {
  category: "intentional",
  reason:
    "The DAT puts this help on the Yes and No option rows, not on the question. The form shows it under the question.",
};

const PARTY_NAME_HELP: Recorded = {
  category: "intentional",
  reason:
    "The DAT's help repeats the list's heading and asks for the entity's address and CEO, which don't fit in the XSD's 30 characters. The form's help says how to write the name; the heading is the section's description.",
};

const SUBMITTED: Recorded = {
  ...SHARED_HELP,
};

/** The interested parties' percentage, stored as a string like the budget amounts. */
const PERCENTAGE: Recorded = {
  category: "intentional",
  reason:
    "The XSD's `PercentageDecimalDataType` is a decimal from 0 to 100 with two decimal places. The form stores it as a string, like the budget amounts, so no value is rounded, and its pattern allows only 0 to 100 with up to two decimals.",
};

/** A free-text element the XSD lets be empty, which the form requires within an entry. */
const NOT_EMPTY: Recorded = {
  category: "intentional",
  reason:
    "The XSD requires the element but allows it to be empty. The DAT marks it mandatory within each entry, so the form asks for at least one character.",
};

const percentage = (list: string): Record<string, Pinned> => ({
  [`${list}/InterestedParty/InterestedPartyFinancialPct/maxLength`]: {
    plan: 6,
    source: null,
    ...PERCENTAGE,
  },
  [`${list}/InterestedParty/InterestedPartyFinancialPct/pattern`]: {
    plan: "^(100([.]0{1,2})?|[0-9]{1,2}([.][0-9]{1,2})?)$",
    source: null,
    ...PERCENTAGE,
  },
  [`${list}/InterestedParty/InterestedPartyFinancialPct/minimum`]: {
    plan: null,
    source: 0,
    ...PERCENTAGE,
  },
  [`${list}/InterestedParty/InterestedPartyFinancialPct/maximum`]: {
    plan: null,
    source: 100,
    ...PERCENTAGE,
  },
});

const upstreamLength = (plan: number, source: number, why: string): Pinned => ({
  plan,
  source,
  category: "upstream",
  reason: why,
});

export const DIFF: FormDiff = {
  slug: "hud-applicant-recipient-disclosure-report",
  xml: "xml-mapping",
  dat: {
    differingLabels: {
      ...addressLabels("1-2", false),
      "4-0": {
        category: "intentional",
        reason:
          "The DAT's label ends with the dollar sign printed before the paper form's box. The form's help says to enter a dollar amount.",
        plan: "4. Amount of HUD Assistance Requested/Received",
        source: "4. Amount of HUD Assistance Requested/Received: $",
      },
      ...addressLabels("5-2", false),
      "P2-1-1": entryStar("Government Agency Name"),
      ...addressLabels("P2-1-2", true),
      "P2-1-3": entryStar("Type of Assistance"),
      "P2-1-4": entryStar("Amount Requested/Provided"),
      "P2-1-5": entryStar("Expected Uses of the Funds"),
      "P2-2": {
        ...ATTACHMENT_LABEL,
        plan: "Additional Information",
        source: "Note: Use additional pages if necessary.",
      },
      "P3-3": {
        ...ATTACHMENT_LABEL,
        plan: "Additional Information",
        source: "Note: Use additional pages if necessary.",
      },
      "P3-7": {
        category: "intentional",
        reason:
          "The DAT's label gives the paper form's date format. Grants.gov fills the date in, so the form leaves the format off.",
        plan: "Date",
        source: "Date (mm/dd/yyyy)",
      },
    },
    differingHelp: {
      "0-6-1": {
        category: "intentional",
        reason:
          "The API's `uei` pre-population rule fills the UEI in, so the form uses the help SGG's other forms give a pre-populated UEI.",
        plan: "UEI of the applicant organization. This field is pre-populated from the Application cover sheet.",
        source: SF424,
      },
      "1-1": forwardPopulated(
        "Enter the legal name of the organization.",
        "It is the name of the organization or individual that submits the application to gain funding, or has received funding or expects to receive funding for a competition project. Where the applicant/recipient is an individual, the last name, first name, and middle initial are displayed.",
      ),
      "1-2a": forwardPopulated(
        "Enter the first line of the street address.",
        "It is the street address of the applicant/recipient.",
      ),
      "1-2b": forwardPopulated(
        "Enter the second line of the street address.",
        "It is the street address of the applicant/recipient.",
      ),
      "1-2c": forwardPopulated(
        "Enter the city.",
        "It is the city of the applicant/recipient.",
      ),
      "1-2d": forwardPopulated(
        "Enter the county or parish.",
        "It is the county of the applicant/recipient.",
      ),
      "1-2e": forwardPopulated(
        "Select the state. This field is required if the country is the United States.",
        "It is the state of the applicant/recipient.",
      ),
      "1-2f": forwardPopulated(
        "Enter the zip / postal code. This field is required if the country is the United States.",
        "It is the five-digit Zone Improvement Plan (ZIP) code that identifies a postal delivery area within a city, state.",
      ),
      "1-2g": forwardPopulated(
        "Select the country.",
        "It is the country containing the city and state.",
      ),
      "1-2h": forwardPopulated(
        "Enter the daytime telephone number.",
        "It is the applicant/recipient telephone number.",
      ),
      "2-0": forwardPopulated(
        "Enter either the TIN or EIN assigned by the Internal Revenue Service.",
        "It is the Employer Identification Number (EIN).",
      ),
      "3-0": forwardPopulated(
        "Enter the formal name of the HUD program under which the assistance is requested.",
        "It is the formal name of the HUD program under which the applicant/recipient is requesting assistance.",
      ),
      "4-0": forwardPopulated(
        "Enter the dollar amount of HUD assistance requested or received.",
        "It is the dollar amount of the HUD assistance being requested or has been received and to which the update report relates.",
      ),
      ...addressHelp("5-2", {
        a: "Enter the street address of the project/activity for which assistance is being sought. This field is required.",
        b: "Enter the street address of the project/activity for which assistance is being sought.",
        c: "Enter the city of the location of the project or activity for which assistance is being sought. This field is required.",
        d: "Enter the county of the location of the project or activity for which assistance is being sought.",
        e: "Select the state of the location of the project or activity for which assistance is being sought. This field is required if the country is the United States.",
        f: "Enter the five-digit Zone Improvement Plan (ZIP) code that identifies a postal delivery area within a city or state. This field is required if the country is the United States.",
        g: "Select the country containing the city and state. This field is required.",
      }),
      "P1-1": {
        ...RADIO_HELP,
        plan: "Select Yes or No to indicate if the application is for a specific project or activity.",
        source: null,
      },
      "P1-2": {
        ...RADIO_HELP,
        plan: "Select Yes or No to indicate if the funding amount requested or received during a fiscal year is in excess of $200,000.",
        source: null,
      },
      ...addressHelp("P2-1-2", {
        a: "Enter the street address of the other government agency (federal, state, local) that is or expected to make available assistance to the project or activity.",
        b: "Enter the street address of the other government agency (federal, state, local) that is or expected to make available assistance to the project or activity.",
        c: "Enter the city of the location of other government agency (federal, state, local) that is making available assistance to the project or activity.",
        d: "Enter the county of the location of the other government agency (federal, state, local) that is making available assistance to the project or activity.",
        e: "Select the state of the government agency from which assistance is being sought.",
        f: "Enter the five-digit Zone Improvement Plan (ZIP) code that identifies a postal delivery area within a city, state.",
        g: "Select the country containing the city and state.",
      }),
      "P3-1-4-1": {
        ...PARTY_NAME_HELP,
        plan: "Enter the full name. For individuals, give the last name first.",
        source:
          "All developers, contractors, or consultants involved in the application for assistance or in the planning, development, or implementation of the project or activity. Enter full name, if person is an entity, must include address of the entity as well as the CEO. List all names alphabetically. If additional space need please add as a .doc attachment in Part III Interested Parties and indicate in the space 'see attachment'.",
      },
      "P3-2-4-1": {
        ...PARTY_NAME_HELP,
        plan: "Enter the full name. For individuals, give the last name first.",
        source:
          "Any other person who has a financial interest in the project or activity for which the assistance is sought that exceeds $50,000 or 10 percent of the assistance (whichever is lower). Enter full name, if person is an entity, must include address of the entity as well as the CEO. List all names alphabetically. If additional space need please add as a .doc attachment in Part III Interested Parties and indicate in the space 'see attachment'.",
      },
      "P3-6": {
        ...SUBMITTED,
        plan: "Completed by Grants.gov upon submission.",
        source: "Completed Upon Submission to Grants.gov",
      },
      "P3-7": {
        ...SUBMITTED,
        plan: "Completed by Grants.gov upon submission.",
        source: "Completed Upon Submission to Grants.gov",
      },
    },
    differingRules: {
      ...Object.fromEntries(
        ["a", "b", "c", "d", "e", "f", "g"].map((letter) => [
          `P2-1-2${letter}/maxOccurs`,
          { plan: 2, source: 1, ...ENTRY_OCCURRENCES },
        ]),
      ),
      "P2-1-5/maxLength": upstreamLength(
        80,
        60,
        "The DAT limits the expected uses to 60 characters. The XSD allows 80, and so does the form.",
      ),
      "P3-1-4-3/maxLength": upstreamLength(
        120,
        15,
        "The DAT limits the type of participation to 15 characters. The XSD's `ProgramActivityTitleDataType` allows 120, and so does the form.",
      ),
      "P3-2-4-3/maxLength": upstreamLength(
        120,
        15,
        "The DAT limits the type of participation to 15 characters. The XSD's `ProgramActivityTitleDataType` allows 120, and so does the form.",
      ),
      "P3-2-4-2/maxLength": upstreamLength(
        35,
        30,
        "The DAT limits the city of residence to 30 characters. The XSD's `CityDataType` allows 35, and so does the form.",
      ),
      "P3-1-4-6/maxLength": { plan: 6, source: 100, ...PERCENTAGE },
      "P3-2-4-6/maxLength": { plan: 6, source: 100, ...PERCENTAGE },
    },
  },
  xsd: {
    differingRules: {
      "OtherGovFunds/FundSources/FundSource/AssistanceType/minLength": {
        plan: 1,
        source: 0,
        ...NOT_EMPTY,
      },
      "OtherGovFunds/FundSources/FundSource/FundExpectedUse/minLength": {
        plan: 1,
        source: 0,
        ...NOT_EMPTY,
      },
      "InterestedParties1/InterestedParty/InterestedPartyOrgName/minLength": {
        plan: 1,
        source: 0,
        ...NOT_EMPTY,
      },
      "InterestedParties2/InterestedParty/InterestedPartyOrgName/minLength": {
        plan: 1,
        source: 0,
        ...NOT_EMPTY,
      },
      ...percentage("InterestedParties1"),
      ...percentage("InterestedParties2"),
    },
  },
  jsonSchemaVsXsd: {
    differingRules: {
      "interested_parties.organizations[].percent/minimum": {
        plan: null,
        source: 0,
        ...PERCENTAGE,
      },
      "interested_parties.organizations[].percent/maximum": {
        plan: null,
        source: 100,
        ...PERCENTAGE,
      },
      "interested_parties.persons[].percent/minimum": {
        plan: null,
        source: 0,
        ...PERCENTAGE,
      },
      "interested_parties.persons[].percent/maximum": {
        plan: null,
        source: 100,
        ...PERCENTAGE,
      },
    },
  },
};
