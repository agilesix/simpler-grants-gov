import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "#xsd/global-library.tsp";
import "./form.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.LobbyingDisclosure;
alias map = Mappings.Target.grantsGovXml;
alias F = Forms.LobbyingDisclosure;
@nsDeclarations
enum Namespaces {
  form: "http://apply.grants.gov/forms/SFLLL_2_0-V2.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
  codes: "http://apply.grants.gov/system/UniversalCodes-V2.0",
  glob: "http://apply.grants.gov/system/Global-V1.0",
}
@ns(Namespaces.form)
model DomesticAddress {
  @Mapping.from(map, F.DomesticAddress.street1)
  @name("Street1")
  street1: string;

  @Mapping.from(map, F.DomesticAddress.street2)
  @name("Street2")
  street2?: string;

  @Mapping.from(map, F.DomesticAddress.city) @name("City") city: string;
  @Mapping.from(map, F.DomesticAddress.state) @name("State") state?: string;

  @Mapping.from(map, F.DomesticAddress.zipCode)
  @name("ZipPostalCode")
  postal?: string;
}
@ns(Namespaces.form)
model MaterialChange {
  @Mapping.from(map, F.MaterialChange.year)
  @name("MaterialChangeYear")
  year: string;

  @Mapping.from(map, F.MaterialChange.quarter)
  @name("MaterialChangeQuarter")
  quarter: int32;

  @Mapping.from(map, F.MaterialChange.lastReportDate)
  @name("LastReportDate")
  date: plainDate;

  @attribute @name("ReportType") reportType: "MaterialChange";
}
// This wrapper shares the reporting relationship's context: classification and entity are siblings.
@ns(Namespaces.form)
model ReportingEntity {
  @Mapping.from(map, F.ReportingRelationship.classification)
  @name("EntityType")
  entityType: string;

  @Mapping.from(map, F.Entity.organization)
  @name("OrganizationName")
  organization: string;

  @Mapping.from(map, F.Entity.address)
  @name("Address")
  address: DomesticAddress;

  @Mapping.from(map, F.Entity.congressionalDistrict)
  @name("CongressionalDistrict")
  district?: string;
}
@ns(Namespaces.form)
model PrimeEntity {
  @Mapping.from(map, F.ReportingRelationship.classification)
  @Mapping.match(#{ SubAwardee: "Prime" })
  @name("EntityType")
  entityType: string;

  @Mapping.from(map, F.PrimeOrganization.organization)
  @name("OrganizationName")
  organization: string;

  @Mapping.from(map, F.PrimeOrganization.address)
  @name("Address")
  address: DomesticAddress;

  @Mapping.from(map, F.PrimeOrganization.congressionalDistrict)
  @name("CongressionalDistrict")
  district?: string;
}
@ns(Namespaces.form)
model Tier {
  @Mapping.from(map, F.ReportingRelationship.tier)
  @name("TierValue")
  value?: int32;

  @Mapping.from(map, F.ReportingRelationship.classification)
  @attribute
  @name("ReportEntityType")
  classification: string;
}
@ns(Namespaces.form)
model ReportEntity {
  @Mapping.from(map, F.ReportingRelationship.classification)
  @Mapping.match(#{ Prime: "Y: Yes", SubAwardee: "N: No" })
  @name("ReportEntityIsPrime")
  isPrime: string;

  @name("ReportingEntity") entity: ReportingEntity;

  @Mapping.when(
    F.ReportingRelationship.classification,
    Operator.equals,
    "SubAwardee"
  )
  @name("PrimeIfSubawardee")
  prime?: PrimeEntity;

  @Mapping.when(
    F.ReportingRelationship.classification,
    Operator.equals,
    "SubAwardee"
  )
  @Mapping.when(F.ReportingRelationship.tier, Operator.exists)
  @name("Tier")
  tier?: Tier;

  @Mapping.from(map, F.ReportingRelationship.classification)
  @attribute
  @name("ReportEntityType")
  classification: string;
}
@ns(Namespaces.form)
model FederalProgram {
  @Mapping.from(map, F.FederalProgram.name)
  @name("FederalProgramName")
  name?: string;

  @Mapping.from(map, F.FederalProgram.assistanceListing)
  @name("CFDANumber")
  listing?: string;
}
@ns(Namespaces.form)
model Registrant {
  @Mapping.from(map, F.LobbyingPerson.name)
  @name("IndividualName")
  name: XSD.GlobLib.HumanNameDataType;

  @Mapping.from(map, F.LobbyingPerson.address)
  @name("Address")
  address?: DomesticAddress;
}
@ns(Namespaces.form)
model Individual {
  @Mapping.from(map, F.LobbyingPerson.name)
  @name("Name")
  name: XSD.GlobLib.HumanNameDataType;

  @Mapping.from(map, F.LobbyingPerson.address)
  @name("Address")
  address?: DomesticAddress;
}
@ns(Namespaces.form)
model Individuals {
  @Mapping.from(map, F.LobbyingDisclosure.individuals)
  @name("Individual")
  @maxItems(10)
  individuals: Individual[];
}
@ns(Namespaces.form)
model SignatureBlock {
  @Mapping.from(map, F.CertifyingOfficial.name)
  @name("Name")
  name: XSD.GlobLib.HumanNameDataType;

  @Mapping.from(map, F.CertifyingOfficial.title) @name("Title") title?: string;

  @Mapping.from(map, F.CertifyingOfficial.phone)
  @name("Telephone")
  phone?: string;

  @Mapping.from(map, F.SFLLLSubmission.date)
  @name("SignedDate")
  signedDate: plainDate;

  @Mapping.from(map, F.SFLLLSubmission.signature)
  @name("Signature")
  signature: string;
}
@ns(Namespaces.form)
@name("LobbyingActivitiesDisclosure_2_0")
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/SFLLL_2_0-V2.0.xsd")
@Mapping.from(map, F.LobbyingDisclosure)
model Root {
  @Mapping.from(map, F.LobbyingDisclosure.actionType)
  @name("FederalActionType")
  actionType: string;

  @Mapping.from(map, F.LobbyingDisclosure.actionStatus)
  @name("FederalActionStatus")
  actionStatus: string;

  @Mapping.from(map, F.LobbyingDisclosure.reportType)
  @name("ReportType")
  reportType: string;

  @Mapping.when(
    F.LobbyingDisclosure.reportType,
    Operator.equals,
    "MaterialChange"
  )
  @Mapping.from(map, F.LobbyingDisclosure.materialChange)
  @name("MaterialChangeSupplement")
  materialChange?: MaterialChange;

  @Mapping.from(map, F.LobbyingDisclosure.reporting)
  @name("ReportEntity")
  reporting: ReportEntity;

  @Mapping.from(map, F.LobbyingDisclosure.federalAgency)
  @name("FederalAgencyDepartment")
  agency: string;

  @Mapping.from(map, F.LobbyingDisclosure.federalProgram)
  @name("FederalProgramName")
  program?: FederalProgram;

  @Mapping.from(map, F.LobbyingDisclosure.actionNumber)
  @name("FederalActionNumber")
  actionNumber?: string;

  @Mapping.from(map, F.LobbyingDisclosure.awardAmount)
  @name("AwardAmount")
  amount?: decimal;

  @Mapping.from(map, F.LobbyingDisclosure.registrant)
  @name("LobbyingRegistrant")
  registrant: Registrant;

  @name("IndividualsPerformingServices") individuals: Individuals;
  @name("SignatureBlock") signature: SignatureBlock;
  @attribute @name("FormVersion") formVersion: "2.0";
}
