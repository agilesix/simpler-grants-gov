import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";

import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "#xsd/attachments.tsp";
import "#xsd/global-library.tsp";

import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;

/** HUD_DisclosureUpdateReport_4_0-V4.0.xsd */
namespace XSD.HUDDisclosureUpdateReport40;

alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Transformation = Mappings.Transforms.Transformation;
alias Form = Forms.HUDDisclosureReport.HUDDisclosureReport;
alias Applicant = Forms.HUDDisclosureReport.Applicant;
alias Project = Forms.HUDDisclosureReport.Project;
alias Thresholds = Forms.HUDDisclosureReport.Thresholds;
alias OtherGov = Forms.HUDDisclosureReport.OtherGovernmentAssistance;
alias Source = Forms.HUDDisclosureReport.FundSource;
alias Parties = Forms.HUDDisclosureReport.InterestedParties;
alias Organization = Forms.HUDDisclosureReport.InterestedOrganization;
alias Person = Forms.HUDDisclosureReport.InterestedPerson;
alias GlobLib = XSD.GlobLib;

@nsDeclarations
enum Namespaces {
  HUD_DisclosureUpdateReport_4_0: "http://apply.grants.gov/forms/HUD_DisclosureUpdateReport_4_0-V4.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
  att: "http://apply.grants.gov/system/Attachments-V1.0",
}

@name("HUD_DisclosureUpdateReport_4_0")
@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/HUD_DisclosureUpdateReport_4_0-V4.0.xsd")
@Mapping.from(grantsGovXml, Form)
model Root {
  @Mapping.from(grantsGovXml, Form.reportType)
  @name("ReportType")
  reportType: string;

  @Mapping.from(grantsGovXml, Applicant.uei)
  @name("SAMUEI")
  samuei: string;

  @name("ApplicantInfo")
  applicantInfo: ApplicantInfo;

  @Mapping.from(grantsGovXml, Form.thresholds)
  @name("ThresholdDeterminations")
  thresholdDeterminations: ThresholdDeterminations;

  @Mapping.from(grantsGovXml, Form.otherGovernmentAssistance)
  @name("OtherGovFunds")
  otherGovFunds?: OtherGovFunds;

  @name("InterestedParties1")
  interestedParties1?: InterestedParties1;

  @name("InterestedParties2")
  interestedParties2?: InterestedParties2;

  @Mapping.from(grantsGovXml, Parties.additionalInformation)
  @name("AdditionalInfo1")
  additionalInfo1?: XSD.Att.AttachedFileDataType;

  @Mapping.from(grantsGovXml, Form.signature)
  @name("ApplicantSignature")
  applicantSignature: string;

  @Mapping.from(grantsGovXml, Form.dateSigned)
  @name("ApplicantSignatureDate")
  applicantSignatureDate: plainDate;

  @attribute @name("FormVersion") formVersion: "4.0";
}

// The applicant and the project share one XSD element.
@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model ApplicantInfo {
  @Mapping.from(grantsGovXml, Applicant.name)
  @name("ApplicantName")
  applicantName: string;

  @Mapping.from(grantsGovXml, Applicant.address)
  @name("ApplicantRecipientAddress")
  applicantRecipientAddress: GlobLib.AddressDataTypeV3;

  @Mapping.from(grantsGovXml, Applicant.phone)
  @name("ApplicantTelephoneNumber")
  applicantTelephoneNumber: string;

  @Mapping.from(grantsGovXml, Applicant.ein)
  @name("ApplicantTaxIdentificationNmbr")
  applicantTaxIdentificationNmbr?: string;

  @Mapping.from(grantsGovXml, Project.programName)
  @name("ProgramName")
  programName: string;

  @Mapping.from(grantsGovXml, Project.requestedAmount)
  @Mapping.transform(Transformation.currencyFormat)
  @name("RequestedFundingAmt")
  requestedFundingAmt: string;

  @Mapping.from(grantsGovXml, Project.name)
  @name("ProjectName")
  projectName: string;

  @Mapping.from(grantsGovXml, Project.address)
  @name("ProjectAddress")
  projectAddress: GlobLib.AddressDataTypeV3;
}

@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model ThresholdDeterminations {
  @Mapping.from(grantsGovXml, Thresholds.specificProject)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("SpecificProjectIndicator")
  specificProjectIndicator: string;

  @Mapping.from(grantsGovXml, Thresholds.exceeds200000)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("Excess200000Indicator")
  excess200000Indicator: string;
}

@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model OtherGovFunds {
  @name("FundSources")
  fundSources?: FundSources;

  @Mapping.from(grantsGovXml, OtherGov.additionalInformation)
  @name("AdditionalInfo")
  additionalInfo?: XSD.Att.AttachedFileDataType;
}

@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model FundSources {
  @Mapping.from(grantsGovXml, OtherGov.sources)
  @name("FundSource")
  @maxItems(2)
  fundSource?: ItemDataType[];
}

/** `ItemDataType` */
@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model ItemDataType {
  @Mapping.from(grantsGovXml, Source.agencyName)
  @name("GovernmentAgencyName")
  governmentAgencyName: string;

  @Mapping.from(grantsGovXml, Source.agencyAddress)
  @name("GovernmentAgencyAddress")
  governmentAgencyAddress: GlobLib.AddressDataTypeV3;

  @Mapping.from(grantsGovXml, Source.type)
  @name("AssistanceType")
  assistanceType: string;

  @Mapping.from(grantsGovXml, Source.amount)
  @Mapping.transform(Transformation.currencyFormat)
  @name("AssistanceAmount")
  assistanceAmount: string;

  @Mapping.from(grantsGovXml, Source.expectedUse)
  @name("FundExpectedUse")
  fundExpectedUse: string;
}

@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model InterestedParties1 {
  @Mapping.from(grantsGovXml, Parties.organizations)
  @name("InterestedParty")
  @maxItems(5)
  interestedParty?: InterestedParties1DataType[];
}

/** `InterestedParties1DataType` */
@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model InterestedParties1DataType {
  @Mapping.from(grantsGovXml, Organization.name)
  @name("InterestedPartyOrgName")
  interestedPartyOrgName: string;

  @Mapping.from(grantsGovXml, Organization.uei)
  @name("InterestedPartyUEI")
  interestedPartyUEI?: string;

  @Mapping.from(grantsGovXml, Organization.participationType)
  @name("InterestedPartyPrtcptnType")
  interestedPartyPrtcptnType: string;

  @Mapping.from(grantsGovXml, Organization.percent)
  @name("InterestedPartyFinancialPct")
  interestedPartyFinancialPct: string;

  @Mapping.from(grantsGovXml, Organization.amount)
  @Mapping.transform(Transformation.currencyFormat)
  @name("InterestedPartyDollarAmount")
  interestedPartyDollarAmount: string;
}

@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model InterestedParties2 {
  @Mapping.from(grantsGovXml, Parties.persons)
  @name("InterestedParty")
  @maxItems(5)
  interestedParty?: InterestedParties2DataType[];
}

/** `InterestedParties2DataType` */
@ns(Namespaces.HUD_DisclosureUpdateReport_4_0)
model InterestedParties2DataType {
  @Mapping.from(grantsGovXml, Person.name)
  @name("InterestedPartyOrgName")
  interestedPartyOrgName: string;

  @Mapping.from(grantsGovXml, Person.city)
  @name("InterestedPartyCity")
  interestedPartyCity?: string;

  @Mapping.from(grantsGovXml, Person.participationType)
  @name("InterestedPartyPrtcptnType")
  interestedPartyPrtcptnType: string;

  @Mapping.from(grantsGovXml, Person.percent)
  @name("InterestedPartyFinancialPct")
  interestedPartyFinancialPct: string;

  @Mapping.from(grantsGovXml, Person.amount)
  @Mapping.transform(Transformation.currencyFormat)
  @name("InterestedPartyDollarAmount")
  interestedPartyDollarAmount: string;
}
