import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";

import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "#xsd/global-library.tsp";

import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;

/** SFLLL_2_0-V2.0.xsd */
namespace XSD.SFLLL20;

alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Form = Forms.SFLLL.SFLLL;
alias Action = Forms.SFLLL.FederalAction;
alias Report = Forms.SFLLL.Report;
alias Change = Forms.SFLLL.MaterialChange;
alias Entity = Forms.SFLLL.ReportingEntity;
alias Awardee = Forms.SFLLL.Awardee;
alias Prime = Forms.SFLLL.PrimeAwardee;
alias USAddress = Forms.SFLLL.USAddress;
alias Registrant = Forms.SFLLL.LobbyingRegistrant;
alias Individual = Forms.SFLLL.Individual;
alias Signer = Forms.SFLLL.SFLLLSigner;
alias GlobLib = XSD.GlobLib;

@nsDeclarations
enum Namespaces {
  SFLLL_2_0: "http://apply.grants.gov/forms/SFLLL_2_0-V2.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}

// The XSD's codes for the reporting entity's type, which `ReportEntityType` attributes and
// `EntityType` elements write.
const EntityCodes = #{ Prime: "Prime", Subawardee: "SubAwardee" };

@name("LobbyingActivitiesDisclosure_2_0")
@ns(Namespaces.SFLLL_2_0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/SFLLL_2_0-V2.0.xsd")
@Mapping.from(grantsGovXml, Form)
model Root {
  @Mapping.from(grantsGovXml, Action.type)
  @Mapping.match(#{
    Contract: "Contract",
    Grant: "Grant",
    `Cooperative Agreement`: "CoopAgree",
    Loan: "Loan",
    `Loan Guarantee`: "LoanGuarantee",
    `Loan Insurance`: "LoanInsurance",
  })
  @name("FederalActionType")
  federalActionType: string;

  @Mapping.from(grantsGovXml, Action.status)
  @Mapping.match(#{
    `Bid/Offer/Application`: "BidOffer",
    `Initial Award`: "InitialAward",
    `Post-Award`: "PostAward",
  })
  @name("FederalActionStatus")
  federalActionStatus: string;

  @Mapping.from(grantsGovXml, Report.type)
  @Mapping.match(#{
    `Initial Filing`: "InitialFiling",
    `Material Change`: "MaterialChange",
  })
  @name("ReportType")
  reportType: string;

  // The DAT hides the material change fields for an initial filing, so a stale answer isn't sent.
  @Mapping.when(Report.type, Operator.equals, "Material Change")
  @Mapping.from(grantsGovXml, Report.materialChange)
  @name("MaterialChangeSupplement")
  materialChangeSupplement?: MaterialChangeSupplement;

  @Mapping.from(grantsGovXml, Form.reportingEntity)
  @name("ReportEntity")
  reportEntity: ReportEntity;

  @Mapping.from(grantsGovXml, Form.federalAgency)
  @name("FederalAgencyDepartment")
  federalAgencyDepartment: string;

  @name("FederalProgramName")
  federalProgramName?: FederalProgramName;

  @Mapping.from(grantsGovXml, Form.federalActionNumber)
  @name("FederalActionNumber")
  federalActionNumber?: string;

  @Mapping.from(grantsGovXml, Form.awardAmount)
  @name("AwardAmount")
  awardAmount?: string;

  @Mapping.from(grantsGovXml, Form.lobbyingRegistrant)
  @name("LobbyingRegistrant")
  lobbyingRegistrant: LobbyingRegistrant;

  @name("IndividualsPerformingServices")
  individualsPerformingServices: IndividualsPerformingServices;

  @Mapping.from(grantsGovXml, Form.signer)
  @name("SignatureBlock")
  signatureBlock: SignatureBlock;

  @attribute @name("FormVersion") formVersion: "2.0";
}

@ns(Namespaces.SFLLL_2_0)
model MaterialChangeSupplement {
  @Mapping.from(grantsGovXml, Change.year)
  @name("MaterialChangeYear")
  materialChangeYear: string;

  @Mapping.from(grantsGovXml, Change.quarter)
  @name("MaterialChangeQuarter")
  materialChangeQuarter: int16;

  @Mapping.from(grantsGovXml, Change.lastReportDate)
  @name("LastReportDate")
  lastReportDate: plainDate;

  @attribute @name("ReportType") reportType: "MaterialChange";
}

@ns(Namespaces.SFLLL_2_0)
model ReportEntity {
  @Mapping.from(grantsGovXml, Entity.entityType)
  @Mapping.match(#{ Prime: "Y: Yes", Subawardee: "N: No" })
  @name("ReportEntityIsPrime")
  reportEntityIsPrime: string;

  // No mapping of its own: `EntityType` reads the entity's type, beside the awardee.
  @name("ReportingEntity")
  reportingEntity: ReportingAwardee;

  // The DAT hides the prime's fields and the tier when the reporting entity is the prime.
  @Mapping.when(Entity.entityType, Operator.equals, "Subawardee")
  @Mapping.from(grantsGovXml, Entity.prime)
  @name("PrimeIfSubawardee")
  primeIfSubawardee?: PrimeIfSubawardee;

  // Leave out the tier when it's blank, as the hand-written form does.
  @Mapping.when(Entity.entityType, Operator.equals, "Subawardee")
  @Mapping.when(Entity.tier, Operator.exists)
  @name("Tier")
  tier?: Tier;

  @attribute
  @Mapping.from(grantsGovXml, Entity.entityType)
  @Mapping.match(EntityCodes)
  @name("ReportEntityType")
  reportEntityType: string;
}

/** The reporting entity: `AwardeeDataType`, with its type from the form. */
@ns(Namespaces.SFLLL_2_0)
model ReportingAwardee {
  @Mapping.from(grantsGovXml, Entity.entityType)
  @Mapping.match(EntityCodes)
  @name("EntityType")
  entityType: string;

  @Mapping.from(grantsGovXml, Awardee.name)
  @name("OrganizationName")
  organizationName: string;

  @Mapping.from(grantsGovXml, Awardee.address)
  @name("Address")
  address: Address;

  @Mapping.from(grantsGovXml, Awardee.congressionalDistrict)
  @name("CongressionalDistrict")
  congressionalDistrict?: string;
}

/** The prime: `AwardeeDataType`, whose type is always Prime. */
@ns(Namespaces.SFLLL_2_0)
model PrimeIfSubawardee {
  @name("EntityType")
  entityType: "Prime";

  @Mapping.from(grantsGovXml, Prime.name)
  @name("OrganizationName")
  organizationName: string;

  @Mapping.from(grantsGovXml, Prime.address)
  @name("Address")
  address: Address;

  @Mapping.from(grantsGovXml, Prime.congressionalDistrict)
  @name("CongressionalDistrict")
  congressionalDistrict?: string;
}

@ns(Namespaces.SFLLL_2_0)
model Tier {
  @Mapping.from(grantsGovXml, Entity.tier)
  @name("TierValue")
  tierValue?: int32;

  @attribute
  @Mapping.from(grantsGovXml, Entity.entityType)
  @Mapping.match(EntityCodes)
  @name("ReportEntityType")
  reportEntityType: string;
}

/** SF-LLL's US address: `Street1`, `Street2`, `City`, `State`, `ZipPostalCode`. */
@ns(Namespaces.SFLLL_2_0)
model Address {
  @Mapping.from(grantsGovXml, USAddress.street1)
  @name("Street1")
  street1: string;

  @Mapping.from(grantsGovXml, USAddress.street2)
  @name("Street2")
  street2?: string;

  @Mapping.from(grantsGovXml, USAddress.city)
  @name("City")
  city: string;

  @Mapping.from(grantsGovXml, USAddress.state)
  @name("State")
  state?: string;

  @Mapping.from(grantsGovXml, USAddress.zipCode)
  @name("ZipPostalCode")
  zipPostalCode?: string;
}

@ns(Namespaces.SFLLL_2_0)
model FederalProgramName {
  @Mapping.from(grantsGovXml, Form.federalProgramName)
  @name("FederalProgramName")
  federalProgramName?: string;

  @Mapping.from(grantsGovXml, Form.assistanceListingNumber)
  @name("CFDANumber")
  cfdaNumber?: string;
}

@ns(Namespaces.SFLLL_2_0)
model LobbyingRegistrant {
  @Mapping.from(grantsGovXml, Registrant.name)
  @name("IndividualName")
  individualName: GlobLib.HumanNameDataType;

  @Mapping.from(grantsGovXml, Registrant.address)
  @name("Address")
  address?: Address;
}

@ns(Namespaces.SFLLL_2_0)
model IndividualsPerformingServices {
  @Mapping.from(grantsGovXml, Form.individualsPerformingServices)
  @name("Individual")
  @minItems(1)
  @maxItems(10)
  individual: IndividualEntry[];
}

@ns(Namespaces.SFLLL_2_0)
model IndividualEntry {
  @Mapping.from(grantsGovXml, Individual.name)
  @name("Name")
  name: GlobLib.HumanNameDataType;

  @Mapping.from(grantsGovXml, Individual.address)
  @name("Address")
  address?: Address;
}

@ns(Namespaces.SFLLL_2_0)
model SignatureBlock {
  @Mapping.from(grantsGovXml, Signer.name)
  @name("Name")
  name: GlobLib.HumanNameDataType;

  @Mapping.from(grantsGovXml, Signer.title)
  @name("Title")
  title?: string;

  @Mapping.from(grantsGovXml, Signer.telephone)
  @name("Telephone")
  telephone?: string;

  @Mapping.from(grantsGovXml, Signer.dateSigned)
  @name("SignedDate")
  signedDate: plainDate;

  @Mapping.from(grantsGovXml, Signer.signature)
  @name("Signature")
  signature: string;
}
