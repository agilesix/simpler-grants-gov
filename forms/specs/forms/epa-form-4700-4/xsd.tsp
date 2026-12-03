import "#mapping/transforms.tsp";
import "#mapping/targets.tsp";
import "./form.tsp";
import "@typespec/xml";
import "form-library-xml";
import "#questions/types/codes.tsp";
import "#questions/types/yes-no.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.EPA47004;
alias Target = Mappings.Target.grantsGovXml;
alias Transform = Mappings.Transforms.Transformation;
alias Names = Forms.EPA47004;
alias Form = Names.EPA47004;

@nsDeclarations
enum Namespaces {
  EPA4700_4_5_0: "http://apply.grants.gov/forms/EPA4700_4_5_0-V5.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
  codes: "http://apply.grants.gov/system/UniversalCodes-V2.0",
}
@name("EPA4700_4_5_0")
@ns(Namespaces.EPA4700_4_5_0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/EPA4700_4_5_0-V5.0.xsd")
@Mapping.from(Target, Form)
model Root {
  @Mapping.from(Target, Form)
  @name("ApplicantInfo")
  applicantInfo: ApplicantInfo;

  @Mapping.from(Target, Form.samUei)
  @name("SAMUEI")
  @minLength(12)
  @maxLength(12)
  samUei: string;

  @Mapping.from(Target, Form.pointOfContactName)
  @name("POCName")
  @minLength(1)
  @maxLength(100)
  pocName: string;

  @Mapping.from(Target, Form.pointOfContactPhoneNumber)
  @name("Phone")
  @minLength(1)
  @maxLength(25)
  phone: string;

  @Mapping.from(Target, Form.pointOfContactEmail)
  @name("Email")
  @minLength(1)
  @maxLength(60)
  email: string;

  @Mapping.from(Target, Form.pointOfContactTitle)
  @name("Title")
  @minLength(1)
  @maxLength(45)
  title: string;

  @Mapping.from(Target, Form.federalFinancialAssistance)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("FederalFinancialAssistanceQuestion")
  federalFinancialAssistance?: string;

  @Mapping.from(Target, Form.civilRightsLawsuitQuestion1)
  @name("CivilRightsLawSuits1")
  @minLength(0)
  @maxLength(4000)
  civilRightsLawsuitQuestion1?: string;

  @Mapping.from(Target, Form.civilRightsLawsuitQuestion2)
  @name("CivilRightsLawSuits2")
  @minLength(0)
  @maxLength(4000)
  civilRightsLawsuitQuestion2?: string;

  @Mapping.from(Target, Form.civilRightsLawsuitQuestion3)
  @name("CivilRightsLawSuits3")
  @minLength(0)
  @maxLength(4000)
  civilRightsLawsuitQuestion3?: string;

  @Mapping.from(Target, Form.constructionFederalAssistance)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("ConstructionFederalAssistance")
  constructionFederalAssistance?: string;

  @Mapping.from(Target, Form.constructionNewFacilities)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Construction")
  constructionNewFacilities?: string;

  @Mapping.from(Target, Form.constructionNewFacilitiesExplanation)
  @name("Construction2")
  @minLength(0)
  @maxLength(500)
  constructionNewFacilitiesExplanation?: string;

  @Mapping.from(Target, Form.notice1)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Notice1")
  notice1?: string;

  @Mapping.from(Target, Form.notice2)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Notice2")
  notice2?: string;

  @Mapping.from(Target, Form.notice3)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Notice3")
  notice3?: string;

  @Mapping.from(Target, Form.notice4)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Notice4")
  notice4?: string;

  @Mapping.from(Target, Form.demographicData)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Demographic")
  demographicData?: string;

  @Mapping.from(Target, Form.policy)
  @Mapping.transform(Transform.booleanToYesNo)
  @name("Policy1")
  policy?: string;

  @Mapping.from(Target, Form.policyExplanation)
  @name("Policy2")
  @minLength(0)
  @maxLength(1000)
  policyExplanation?: string;

  @Mapping.from(Target, Form.programExplanation)
  @name("Program")
  @minLength(0)
  @maxLength(1000)
  programExplanation?: string;

  @Mapping.from(Target, Form.applicantSignature)
  @name("ApplicantSignature")
  applicantSignature: ApplicantSignature;

  @attribute
  @name("FormVersion")
  @ns(Namespaces.EPA4700_4_5_0)
  formVersion: "5.0";
}
@ns(Namespaces.EPA4700_4_5_0)
model ApplicantInfo {
  @Mapping.from(Target, Form.applicantName)
  @name("ApplicantName")
  @minLength(1)
  @maxLength(60)
  applicantName: string;

  @Mapping.from(Target, Form.applicantAddress)
  @name("ApplicantAddress")
  applicantAddress: ApplicantAddress;
}
@ns(Namespaces.EPA4700_4_5_0)
model ApplicantAddress {
  @Mapping.from(Target, Names.DomesticApplicantAddress.address)
  @name("Address")
  @minLength(0)
  @maxLength(110)
  address: string;

  @Mapping.from(Target, Names.DomesticApplicantAddress.city)
  @name("City")
  @minLength(1)
  @maxLength(35)
  city: string;

  @Mapping.from(Target, Names.DomesticApplicantAddress.state)
  @name("State")
  state: Questions.Types.StateCode;

  @Mapping.from(Target, Names.DomesticApplicantAddress.zipCode)
  @name("ZipCode")
  @minLength(1)
  @maxLength(30)
  zipCode: string;
}
@ns(Namespaces.EPA4700_4_5_0)
model ApplicantSignature {
  @Mapping.from(Target, Names.ApplicantSignature.aorSignature)
  @name("AORSignature")
  @minLength(1)
  @maxLength(144)
  aorSignature: string;

  @Mapping.from(Target, Names.ApplicantSignature.aorTitle)
  @name("PersonTitle")
  @minLength(1)
  @maxLength(45)
  personTitle: string;

  @Mapping.from(Target, Names.ApplicantSignature.submittedDate)
  @name("SubmittedDate")
  submittedDate: plainDate;
}
