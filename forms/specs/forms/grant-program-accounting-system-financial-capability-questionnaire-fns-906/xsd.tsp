import "@typespec/xml";
import "form-library-xml";
import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "#xsd/global-library.tsp";
import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;
namespace XSD.FNS906;

alias F = Forms.FNS906;
alias Target = Mappings.Target.grantsGovXml;
@nsDeclarations
enum Namespaces {
  n0: "http://apply.grants.gov/forms/FNS_906-V1.0",
  codes: "http://apply.grants.gov/system/UniversalCodes-V2.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}

@name("FNS_906")
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/FNS_906-V1.0.xsd")
@ns(Namespaces.n0)
@Mapping.from(Target, F.FNS906Questionnaire)
model Root {
  @Mapping.from(Target, F.FNS906Questionnaire.organizationName)
  @name("OrganizationName")
  organizationName: string;

  @Mapping.from(Target, F.FNS906Questionnaire.organizationUei)
  @name("UEINumber")
  uEINumber: string;

  @Mapping.from(Target, F.FNS906Questionnaire.federalAward)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("FederalAward")
  federalAward: string;

  @Mapping.from(Target, F.FNS906Questionnaire.accountingSoftware)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("AccountingSoftware")
  accountingSoftware: string;

  @Mapping.from(Target, F.FNS906Questionnaire.programFunds)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("ProgramFunds")
  programFunds: string;

  @Mapping.from(Target, F.FNS906Questionnaire.dedicatedMonitoring)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("DedicatedMonitoring")
  dedicatedMonitoring: string;

  @Mapping.from(Target, F.FNS906Questionnaire.separateDuties)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("SeparateDuties")
  separateDuties: string;

  @Mapping.from(Target, F.FNS906Questionnaire.allocateEffort)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("AllocateEffort")
  allocateEffort: string;

  @Mapping.from(Target, F.FNS906Questionnaire.managementSystem)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("ManagementSystem")
  managementSystem: string;

  @Mapping.from(Target, F.FNS906Questionnaire.audited)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @name("Audited")
  audited: string;

  @Mapping.from(Target, F.FNS906Questionnaire.qualifiedOpinion)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @Mapping.when(F.FNS906Questionnaire.audited, Operator.equals, true)
  @name("QualifiedOpinion")
  qualifiedOpinion?: string;

  @Mapping.from(Target, F.FNS906Questionnaire.materialWeakness)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @Mapping.when(F.FNS906Questionnaire.audited, Operator.equals, true)
  @name("MaterialWeakness")
  materialWeakness?: string;

  @Mapping.from(Target, F.FNS906Questionnaire.significantDeficiency)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @Mapping.when(F.FNS906Questionnaire.audited, Operator.equals, true)
  @name("SignificantDeficiency")
  significantDeficiency?: string;

  @Mapping.from(Target, F.FNS906Questionnaire.hyperlink)
  @name("Hyperlink")
  hyperlink?: string;

  @Mapping.from(Target, F.FNS906Questionnaire.additionalInformation)
  @name("AdditionalInformation")
  additionalInformation?: string;

  @Mapping.from(Target, F.FNS906Questionnaire.signature)
  @name("Signature")
  signature: string;

  @Mapping.from(Target, F.FNS906Questionnaire.signatureDate)
  @name("SignatureDate")
  signatureDate: plainDate;

  @Mapping.from(Target, F.FNS906Questionnaire.authorizedRepresentative)
  @name("AuthorizedRepresentative")
  authorizedRepresentative: XSD.GlobLib.HumanNameDataType;

  @Mapping.from(Target, F.FNS906Questionnaire.phone)
  @name("Phone")
  phone: string;

  @Mapping.from(Target, F.FNS906Questionnaire.email)
  @name("Email")
  email: string;

  @attribute @name("FormVersion") formVersion: "1.0";
}
