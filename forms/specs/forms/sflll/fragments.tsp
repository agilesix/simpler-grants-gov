import "simpler-forms";
import "simpler-forms-sgg";

import "#questions/certification/index.tsp";
import "#questions/person/name.tsp";
import "#questions/person/title.tsp";
import "#questions/types/address.tsp";
import "#questions/types/codes.tsp";
import "#questions/types/congressional-district.tsp";
import "#questions/types/contact-info.tsp";

using SimplerForms;

namespace Forms.SFLLL;

// Show each choice in title case, as other SGG forms do. xsd.tsp writes the XSD's codes.

/** The type of covered Federal action. */
enum FederalActionType {
  contract: "Contract",
  grant: "Grant",
  cooperativeAgreement: "Cooperative Agreement",
  loan: "Loan",
  loanGuarantee: "Loan Guarantee",
  loanInsurance: "Loan Insurance",
}

/** The status of the covered Federal action. */
enum FederalActionStatus {
  bidOffer: "Bid/Offer/Application",
  initialAward: "Initial Award",
  postAward: "Post-Award",
}

/** Whether the report is the first one or follows a material change. */
enum SFLLLReportType {
  initialFiling: "Initial Filing",
  materialChange: "Material Change",
}

/** Whether the reporting entity is the prime recipient or a subawardee. */
enum EntityType {
  prime: "Prime",
  subawardee: "Subawardee",
}

model FederalAction {
  /** Identify the type of covered Federal action for which lobbying activity is and/or has been secured to influence the outcome of a covered Federal action. This field is required. */
  @UI.label("Type of Federal Action")
  type: FederalActionType;

  /** Identify the status of the covered Federal action. This field is required. */
  @UI.label("Status of Federal Action")
  status: FederalActionStatus;
}

model Report {
  /** Identify the appropriate classification of this report. If this is a follow up report caused by a material change to the information previously reported, enter the year and quarter in which the change occurred. Enter the date of the previously submitted report by this reporting entity for this covered Federal action. This field is required. */
  @UI.label("Report Type")
  type: SFLLLReportType;

  @Validation.requiredWhenPath("type", SFLLLReportType.materialChange)
  @UI.enabledWhen(Report.type, SFLLLReportType.materialChange)
  materialChange?: MaterialChange;
}

/** The year, quarter, and last report date of a material change. */
@UI.label("For Material Change Only")
model MaterialChange {
  // `xs:gYear`, stored as four digits. XSD 1.0 has no year 0000.
  /** If this is a follow up report caused by a material change to the information previously reported, enter the year in which the change occurred. */
  @UI.label("Year")
  @minLength(4)
  @maxLength(4)
  @pattern("^[1-9][0-9]{3}$")
  year: string;

  /** If this is a follow up report caused by a material change to the information previously reported, enter the quarter in which the change occurred. */
  @UI.label("Quarter")
  @minValue(1)
  @maxValue(4)
  quarter: int16;

  /** Enter the date of the previously submitted report by this reporting entity for this covered Federal action. */
  @UI.label("Date of Last Report")
  lastReportDate: plainDate;
}

model ReportingEntity {
  /** Check the appropriate classification of the reporting entity that designates if it is, or expects to be, a prime or subaward recipient. */
  @UI.label("Reporting Entity")
  entityType: EntityType;

  /** Identify the tier of the subawardee, e.g., the first subawardee of the prime is the 1st tier. */
  @UI.label("Tier if known")
  @UI.enabledWhen(ReportingEntity.entityType, EntityType.subawardee)
  @minValue(1)
  @maxValue(99)
  tier?: int32;

  awardee: Awardee;

  @Validation.requiredWhenPath("entityType", EntityType.subawardee)
  @UI.enabledWhen(ReportingEntity.entityType, EntityType.subawardee)
  prime?: PrimeAwardee;
}

// SF-LLL's addresses are US only: the bank address's street, city, state, and ZIP, without
// county, province, or country.
/** A US address. */
model USAddress {
  /** Enter the first line of the street address. */
  @UI.label("Street 1")
  street1: Questions.Types.AddressParts.Street1;

  /** Enter the second line of the street address. */
  @UI.label("Street 2")
  street2?: Questions.Types.AddressParts.Street2;

  /** Enter the city. */
  @UI.label("City")
  city: Questions.Types.AddressParts.City;

  /** Select the state. */
  @UI.label("State")
  state?: Questions.Types.StateCode;

  // The DAT's business rules limit the zip to 10 characters, as the hand-written form does.
  /** Enter the Zip Code (or ZIP+4). */
  @UI.label("Zip")
  @maxLength(10)
  zipCode?: Questions.Types.AddressParts.ZipCode;
}

/** An organization that receives the award, and its address. */
model Awardee {
  /** Enter the name of the organization. This field is required. */
  @UI.label("Name")
  @minLength(1)
  @maxLength(60)
  name: string;

  @UI.label("Address")
  address: USAddress;

  /** If known, enter the Congressional District as two state characters, a hyphen, and three characters (e.g., CA-005). */
  @UI.label("Congressional District, if known")
  congressionalDistrict?: Questions.Types.CongressionalDistrictCode;
}

/** The prime Federal recipient, when the reporting entity is a subawardee. */
model PrimeAwardee is Awardee;

model LobbyingRegistrant {
  name: Questions.People.PersonName;

  @UI.label("Address")
  address?: USAddress;
}

/** An individual performing services, with an address if it differs from the registrant's. */
model Individual {
  name: Questions.People.PersonName;

  @UI.label("Address")
  address?: USAddress;
}

// The bank `Signer`'s keys, with SF-LLL's optional title and its telephone.
/** The certifying official who signs the form. */
model SFLLLSigner {
  name: Questions.People.PersonName;

  /** Enter the title of the Certifying Official. */
  @UI.label("Title")
  title?: Questions.People.PersonTitle;

  /** Enter the telephone number of the certifying official. */
  @UI.label("Telephone No.")
  telephone?: Questions.Types.PhoneNumber;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Signature")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Date")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  dateSigned?: Questions.Certifications.DateSigned;
}
