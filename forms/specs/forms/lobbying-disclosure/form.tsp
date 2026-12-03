import "simpler-forms";
import "simpler-forms-sgg";
import "#forms/index.tsp";
import "#questions/person/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/types/address.tsp";
import "#questions/types/contact-info.tsp";
import "#questions/certification/index.tsp";
import "#questions/types/budget.tsp";
using SimplerForms;
namespace Forms.LobbyingDisclosure;
enum ActionType {
  Contract,
  Grant,
  CoopAgree,
  Loan,
  LoanGuarantee,
  LoanInsurance,
}
enum ActionStatus {
  BidOffer,
  InitialAward,
  PostAward,
}
enum ReportType {
  InitialFiling,
  MaterialChange,
}
enum EntityClassification {
  Prime,
  SubAwardee,
}
enum Quarter {
  Q1: 1,
  Q2: 2,
  Q3: 3,
  Q4: 4,
}
@minLength(4)
@maxLength(4)
@pattern("^[1-9][0-9]{3}$")
scalar ReportYear extends string;
@minValue(0)
@maxValue(99)
scalar Tier extends int32;
@minLength(1)
@maxLength(6)
scalar ReportDistrict extends string;
/** The SF-LLL address includes street, city, state and ZIP code. */
model DomesticAddress {
  @UI.label("Street 1") street1: Questions.Types.AddressParts.Street1;
  @UI.label("Street 2") street2?: Questions.Types.AddressParts.Street2;
  @UI.label("City") city: Questions.Types.AddressParts.City;
  @UI.label("State") state?: Questions.Types.StateCode;

  @maxLength(10)
  @UI.label("ZIP code")
  zipCode?: Questions.Types.AddressParts.ZipCode;
}
model Entity {
  @UI.label("Name") organization: Questions.Organizations.OrgName;
  @UI.label("Address") address: DomesticAddress;

  @UI.label("Congressional District, if known")
  congressionalDistrict?: ReportDistrict;
}
model PrimeOrganization {
  @UI.label("Name") organization: Questions.Organizations.OrgName;
  @UI.label("Address") address: DomesticAddress;

  @UI.label("Congressional District, if known")
  congressionalDistrict?: ReportDistrict;
}
/** The classification, reporting entity and conditional prime are one reporting relationship. */
model ReportingRelationship {
  /** Select the classification of the reporting entity. */
  @UI.label("Reporting Entity Classification")
  classification: EntityClassification;

  @UI.label("Reporting Entity") entity: Entity;

  /** Enter the subaward tier if known. A direct subaward from the prime is tier 1. */
  @UI.label("Tier if known")
  @UI.visibleWhen(
    ReportingRelationship.classification,
    EntityClassification.SubAwardee
  )
  tier?: Tier;

  @UI.label("Prime Organization")
  @UI.visibleWhen(
    ReportingRelationship.classification,
    EntityClassification.SubAwardee
  )
  primeEntity?: PrimeOrganization;
}
model LobbyingPerson {
  @UI.label("Name") name: Questions.People.PersonName;
  @UI.label("Address") address?: DomesticAddress;
}
model MaterialChange {
  /** Enter the four-digit year when the change occurred. */
  @UI.label("Year") year: ReportYear;

  /** Select the quarter when the change occurred. */
  @UI.label("Quarter") quarter: Quarter;

  /** Enter the date your organization last filed a report for this federal action. */
  @UI.label("Date of last report") lastReportDate: plainDate;
}
model FederalProgram {
  @UI.label("Federal Program Name/Description")
  @minLength(1)
  @maxLength(120)
  @Sgg.prePopulate(Sgg.PrePopulationRule.assistanceListingTitle)
  name?: string;

  @UI.label("Assistance Listing Number, if applicable")
  @minLength(1)
  @maxLength(15)
  @Sgg.prePopulate(Sgg.PrePopulationRule.assistanceListingNumber)
  assistanceListing?: string;
}
model SFLLLSubmission {
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  date?: Questions.Certifications.DateSigned;
}
model CertifyingOfficial {
  name: Questions.People.PersonName;
  @UI.label("Title") title?: Questions.People.PersonTitle;
  @UI.label("Telephone No.") phone?: Questions.Types.PhoneNumber;
}
@Meta.form(#{
  id: "lobbying-disclosure",
  formName: "Disclosure of Lobbying Activities (SF-LLL)",
})
@GrantsGov.form(#{
  legacyFormId: 670,
  shortFormName: "SFLLL_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "4040-0013",
  expirationDate: "2028-06-30",
})
@Validation.requiredPathWhen(
  "materialChange",
  "reportType",
  ReportType.MaterialChange
)
model LobbyingDisclosure {
  /** Choose the type of federal action the lobbying activity was intended to influence. */
  @UI.label("Type of Federal Action") actionType: ActionType;

  /** Choose the stage of the federal action when the lobbying activity occurred. */
  @UI.label("Status of Federal Action") actionStatus: ActionStatus;

  /** Select Initial Filing for a new report or Material Change to update a prior report. */
  @UI.label("Report Type") reportType: ReportType;

  @UI.label("Material Change")
  @UI.visibleWhen(LobbyingDisclosure.reportType, ReportType.MaterialChange)
  materialChange?: MaterialChange;

  @Validation.requiredPathWhen(
    "primeEntity",
    "classification",
    EntityClassification.SubAwardee
  )
  @UI.label("Reporting Relationship")
  reporting: ReportingRelationship;

  /** Enter the name of the federal agency making the award, loan or other commitment. */
  @UI.label("Federal Department or Agency")
  @minLength(1)
  @maxLength(40)
  federalAgency: string;

  @UI.label("Federal Program") federalProgram?: FederalProgram;

  /** Enter the number that identifies the federal action, such as the award or funding opportunity number. */
  @UI.label("Federal Action Number, if known")
  @minLength(1)
  @maxLength(110)
  actionNumber?: string;

  /** Enter the amount the federal agency awarded or committed to the prime recipient, if known. */
  @UI.label("Award Amount, if known")
  awardAmount?: Questions.Types.BudgetAmount;

  @UI.label("Lobbying Registrant") registrant: LobbyingPerson;

  /** Include each lobbyist’s address only if it differs from the registrant’s address. */
  @UI.label("Individuals Performing Services")
  @minItems(1)
  @maxItems(10)
  @UI.widget(Rendering.Widget.CollapsibleFieldList)
  individuals: LobbyingPerson[];

  @UI.label("Certifying Official") certifyingOfficial: CertifyingOfficial;
  @UI.label("Submission") submission?: SFLLLSubmission;
}
