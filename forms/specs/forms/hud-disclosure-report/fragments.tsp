import "simpler-forms";
import "simpler-forms-sgg";

import "#questions/organization/index.tsp";
import "#questions/types/address.tsp";
import "#questions/types/attachment.tsp";
import "#questions/types/budget.tsp";
import "#questions/types/contact-info.tsp";
import "#questions/types/yes-no.tsp";

using SimplerForms;

namespace Forms.HUDDisclosureReport;

// The XSD's two values, which the form stores as they are.
/** Whether this is the first report or an update. */
enum ReportType {
  initial: "INITIAL",
  update: "UPDATE",
}

// Grants.gov copies every answer here but the UEI from the SF-424. The API has no rule for
// those yet (#13670), so the applicant enters them.
/** The applicant or recipient. */
@UI.label("Applicant/Recipient")
model Applicant {
  /** UEI of the applicant organization. This field is pre-populated from the Application cover sheet. */
  @UI.label("UEI Number")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.prePopulate(Sgg.PrePopulationRule.uei)
  uei: Questions.Organizations.OrgUei;

  @UI.label("Applicant Name")
  name: Questions.Organizations.OrgName;

  address: Questions.Types.Address;

  @UI.label("Phone")
  phone: Questions.Types.PhoneNumber;

  // `globLib:EmployerIDDataType`
  @UI.label("2. Employer ID Number (do not include individual social security numbers)")
  ein?: Questions.Organizations.OrgEin;
}

/** The project or activity the HUD assistance is for. */
@UI.label("Project")
model Project {
  // `globLib:ProgramActivityTitleDataType`
  /** Enter the formal name of the HUD program under which the assistance is requested. */
  @UI.label("3. HUD Program Name")
  @minLength(1)
  @maxLength(120)
  programName: string;

  /** Enter the dollar amount of HUD assistance requested or received. */
  @UI.label("4. Amount of HUD Assistance Requested/Received")
  requestedAmount: Questions.Types.BudgetAmount;

  // `globLib:ProjectNameDataType`
  /** Enter a description that identifies the project for which assistance is sought. For existing projects, it is recommended to begin with the most appropriate government identifying number (e.g., RFP number, IFB number, grant announcement number, or grant, contract, or loan number). This field is required. */
  @UI.label("Project Name")
  @minLength(1)
  @maxLength(60)
  name: string;

  address: Questions.Types.Address;
}

/** Part I's two questions. A No to either means Parts II and III can be left blank. */
@UI.label("Threshold Determinations")
model Thresholds {
  /** Select Yes or No to indicate if the application is for a specific project or activity. */
  @UI.label("1. Are you applying for assistance for a specific project or activity? These terms do not include formula grants, such as public housing operating subsidy or CDBG block grants. For further information see 24 CFR Sec. 4.3.")
  specificProject: Questions.Types.YesNo;

  /** Select Yes or No to indicate if the funding amount requested or received during a fiscal year is in excess of $200,000. */
  @UI.label("2. Have you received or do you expect to receive assistance within the jurisdiction of the Department (HUD), involving the project or activity in this application, in excess of $200,000 during this fiscal year (Oct. 1-Sep. 30)? For further information, see 24 CFR 4.9.")
  exceeds200000: Questions.Types.YesNo;
}

/** Part II: other government assistance, and the expected sources and uses of funds. */
model OtherGovernmentAssistance {
  @maxItems(2)
  sources?: FundSource[];

  /** Attach a file containing text providing additional information on Other Government Support. */
  @UI.label("Additional Information")
  additionalInformation?: Questions.Types.Attachment;
}

/** One other government agency that provides, or is expected to provide, assistance. */
model FundSource {
  /** Enter the name of the other government agency (federal, state, local) that is or expected to make available assistance to the project or activity. */
  @UI.label("Government Agency Name")
  agencyName: Questions.Organizations.OrgName;

  @UI.label("Government Agency Address")
  agencyAddress: Questions.Types.Address;

  /** Enter the type of other government (e.g., loan, grant, loan insurance). */
  @UI.label("Type of Assistance")
  @minLength(1)
  @maxLength(15)
  type: string;

  /** Enter the dollar amount of the other government assistance that is, or is expected to be, made available with respect to the project or activities for which the HUD assistance sought (applicants) or has been provided (recipients). */
  @UI.label("Amount Requested/Provided")
  amount: Questions.Types.BudgetAmount;

  /** Enter each reportable use of funds, must clearly identify the purpose to which they are to be put. Reasonable aggregations may be used, such as "total structure" to include a number of structural costs, such as roof, elevators, exterior masonry, etc. */
  @UI.label("Expected Uses of the Funds")
  @minLength(1)
  @maxLength(80)
  expectedUse: string;
}

/** Part III: the people and organizations with a financial interest in the project. */
model InterestedParties {
  @maxItems(5)
  organizations?: InterestedOrganization[];

  @maxItems(5)
  persons?: InterestedPerson[];

  /** Attach a file containing text providing additional information on Interested Parties. */
  @UI.label("Additional Information")
  additionalInformation?: Questions.Types.Attachment;
}

// The XSD's `InterestedPartyOrgName`: up to 30 characters, for an organization or a person.
/** Enter the full name. For individuals, give the last name first. */
@minLength(1)
@maxLength(30)
scalar PartyName extends string;

// `globLib:ProgramActivityTitleDataType`
/** Enter the type of participation in the project or activity: the person's specific role (e.g. contractor, consultant, planner, investor). */
@minLength(1)
@maxLength(120)
scalar ParticipationType extends string;

// `globLib:PercentageDecimalDataType`: 0 to 100, with up to two decimal places. Stored as a
// string, like `BudgetAmount`, so no percentage is rounded.
/** Enter the financial interest in the project or activity expressed as a percentage of the amount of the HUD assistance involved. */
@pattern("^(100([.]0{1,2})?|[0-9]{1,2}([.][0-9]{1,2})?)$")
@maxLength(6)
scalar Percentage extends string;

/** A developer, contractor, or consultant involved in the application or the project. */
model InterestedOrganization {
  @UI.label("Name")
  name: PartyName;

  /** Enter the Unique Entity Identifier (UEI), for non-individuals, or city of residence, for individuals, for each organization and person listed. This field is optional. */
  @UI.label("Unique Entity ID")
  uei?: Questions.Organizations.OrgUei;

  /** Enter the type of participation in the project or activity for each person listed: i.e. , the person’s specific role in the project or activity (e.g. contractor, consultant, planner, investor). */
  @UI.label("Type of Participation in Project/Activity")
  participationType: ParticipationType;

  /** Enter the financial interest in the project or activity expressed as a dollar amount. */
  @UI.label("Financial Interest in Project/Activity ($)")
  amount: Questions.Types.BudgetAmount;

  @UI.label("Financial Interest in Project/Activity (%)")
  percent: Percentage;
}

/** Any other person whose financial interest exceeds $50,000 or 10 percent of the assistance. */
model InterestedPerson {
  @UI.label("Name")
  name: PartyName;

  /** Enter the Unique Entity Identifier (UEI), for non-individuals, or city of residence, for individuals, for each organization and person listed. This field is optional. */
  @UI.label("City of Residence")
  city?: Questions.Types.AddressParts.City;

  /** Enter the type of participation in the project or activity for each person listed: i.e. , the person's specific role in the project or activity (e.g. contractor, consultant, planner, investor). */
  @UI.label("Type of Participation in Project/Activity")
  participationType: ParticipationType;

  /** Enter the financial interest in the project or activity expressed as a dollar amount. */
  @UI.label("Financial Interest in Project/Activity ($)")
  amount: Questions.Types.BudgetAmount;

  @UI.label("Financial Interest in Project/Activity (%)")
  percent: Percentage;
}
