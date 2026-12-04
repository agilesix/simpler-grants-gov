import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";

import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";

import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;

/** ForeignDisclosure-V1.0.xsd */
namespace XSD.ForeignDisclosure10;

alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Transformation = Mappings.Transforms.Transformation;
alias Form = Forms.ForeignRelationships;

@nsDeclarations
enum Namespaces {
  ForeignDisclosure: "http://apply.grants.gov/forms/ForeignDisclosure-V1.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}

@name("ForeignDisclosure")
@ns(Namespaces.ForeignDisclosure)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/ForeignDisclosure-V1.0.xsd")
@Mapping.from(grantsGovXml, Form.ForeignRelationships)
model Root {
  @Mapping.from(grantsGovXml, Form.ForeignRelationships.organizationName)
  @name("ApplicantName")
  applicantName: string;

  @Mapping.from(grantsGovXml, Form.ForeignRelationships.ein)
  @name("EIN")
  ein: string;

  @Mapping.from(grantsGovXml, Form.TalentRecruitment.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("ForeignTalentRecruitment")
  foreignTalentRecruitment: string;

  @Mapping.from(grantsGovXml, Form.TalentRecruitment.details)
  @name("ForeignTalentRecruitmentDetails")
  foreignTalentRecruitmentDetails?: string;

  @Mapping.from(grantsGovXml, Form.ForeignFunding.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("ForeignFunding")
  foreignFunding: string;

  @Mapping.from(grantsGovXml, Form.ForeignFunding.details)
  @name("ForeignFundingDetails")
  foreignFundingDetails?: string;

  @Mapping.from(grantsGovXml, Form.ForeignOwned.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("ForeignOwned")
  foreignOwned: string;

  @Mapping.from(grantsGovXml, Form.ForeignOwned.details)
  @name("ForeignOwnedDetails")
  foreignOwnedDetails?: string;

  @Mapping.from(grantsGovXml, Form.WhollyForeignOwned.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("WhollyForeignOwned")
  whollyForeignOwned: string;

  @Mapping.from(grantsGovXml, Form.WhollyForeignOwned.details)
  @name("WhollyForeignOwnedDetails")
  whollyForeignOwnedDetails?: string;

  @Mapping.from(grantsGovXml, Form.VentureCapital.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("VentureCapital")
  ventureCapital: string;

  @Mapping.from(grantsGovXml, Form.VentureCapital.foreignAffiliation)
  @Mapping.match(#{
    Yes: "Y: Yes",
    No: "N: No",
    `Unable to determine`: "Unable to determine",
  })
  @name("ForeignAffiliation")
  foreignAffiliation?: string;

  @Mapping.from(grantsGovXml, Form.VentureCapital.details)
  @name("ForeignAffiliationDetails")
  foreignAffiliationDetails?: string;

  @Mapping.from(grantsGovXml, Form.SalesTransfers.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("SalesTransfers")
  salesTransfers: string;

  @Mapping.from(grantsGovXml, Form.SalesTransfers.details)
  @name("SalesTransfersDetails")
  salesTransfersDetails?: string;

  @Mapping.from(grantsGovXml, Form.RelatedForeignBusiness.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("RelatedForeignBusiness")
  relatedForeignBusiness: string;

  @Mapping.from(grantsGovXml, Form.RelatedForeignBusiness.details)
  @name("RelatedForeignBusinessDetails")
  relatedForeignBusinessDetails?: string;

  @Mapping.from(grantsGovXml, Form.ForeignInstitution.answer)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("ForeignInstitution")
  foreignInstitution: string;

  @Mapping.from(grantsGovXml, Form.ForeignInstitution.details)
  @name("ForeignInstitutionDetails")
  foreignInstitutionDetails?: string;

  @attribute @name("FormVersion") formVersion: "1.0";
}
