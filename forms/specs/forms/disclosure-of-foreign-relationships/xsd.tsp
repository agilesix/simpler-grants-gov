import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "./form.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.DisclosureOfForeignRelationships;
alias target = Mappings.Target.grantsGovXml;
alias Form = Forms.DisclosureOfForeignRelationships.ForeignRelationshipsForm;
alias yesNo = Mappings.Transforms.Transformation.booleanToYesNo;
@nsDeclarations
enum Namespaces {
  n0: "http://apply.grants.gov/forms/ForeignDisclosure-V1.0",
}
@name("ForeignDisclosure")
@ns(Namespaces.n0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/ForeignDisclosure-V1.0.xsd")
@Mapping.from(target, Form)
model ForeignDisclosure {
  @ns(Namespaces.n0)
  @name("ApplicantName")
  @Mapping.from(target, Form.applicant_name)
  applicant_name: string;

  @ns(Namespaces.n0)
  @name("EIN")
  @Mapping.from(target, Form.ein)
  ein: string;

  @ns(Namespaces.n0)
  @name("ForeignTalentRecruitment")
  @Mapping.from(target, Form.foreign_talent_recruitment)
  @Mapping.transform(yesNo)
  foreign_talent_recruitment: string;

  @ns(Namespaces.n0)
  @name("ForeignTalentRecruitmentDetails")
  @Mapping.from(target, Form.foreign_talent_recruitment_details)
  @Mapping.when(Form.foreign_talent_recruitment, Operator.equals, true)
  foreign_talent_recruitment_details?: string;

  @ns(Namespaces.n0)
  @name("ForeignFunding")
  @Mapping.from(target, Form.foreign_funding)
  @Mapping.transform(yesNo)
  foreign_funding: string;

  @ns(Namespaces.n0)
  @name("ForeignFundingDetails")
  @Mapping.from(target, Form.foreign_funding_details)
  @Mapping.when(Form.foreign_funding, Operator.equals, true)
  foreign_funding_details?: string;

  @ns(Namespaces.n0)
  @name("ForeignOwned")
  @Mapping.from(target, Form.foreign_owned)
  @Mapping.transform(yesNo)
  foreign_owned: string;

  @ns(Namespaces.n0)
  @name("ForeignOwnedDetails")
  @Mapping.from(target, Form.foreign_owned_details)
  @Mapping.when(Form.foreign_owned, Operator.equals, true)
  foreign_owned_details?: string;

  @ns(Namespaces.n0)
  @name("WhollyForeignOwned")
  @Mapping.from(target, Form.wholly_foreign_owned)
  @Mapping.transform(yesNo)
  wholly_foreign_owned: string;

  @ns(Namespaces.n0)
  @name("WhollyForeignOwnedDetails")
  @Mapping.from(target, Form.wholly_foreign_owned_details)
  @Mapping.when(Form.wholly_foreign_owned, Operator.equals, true)
  wholly_foreign_owned_details?: string;

  @ns(Namespaces.n0)
  @name("VentureCapital")
  @Mapping.from(target, Form.venture_capital)
  @Mapping.transform(yesNo)
  venture_capital: string;

  @ns(Namespaces.n0)
  @name("ForeignAffiliation")
  @Mapping.from(target, Form.foreign_affiliation)
  @Mapping.when(Form.venture_capital, Operator.equals, true)
  foreign_affiliation?: string;

  @ns(Namespaces.n0)
  @name("ForeignAffiliationDetails")
  @Mapping.from(target, Form.foreign_affiliation_details)
  @Mapping.when(Form.venture_capital, Operator.equals, true)
  @Mapping.when(
    Form.foreign_affiliation,
    Operator.in,
    #["Y: Yes", "Unable to determine"]
  )
  foreign_affiliation_details?: string;

  @ns(Namespaces.n0)
  @name("SalesTransfers")
  @Mapping.from(target, Form.sales_transfers)
  @Mapping.transform(yesNo)
  sales_transfers: string;

  @ns(Namespaces.n0)
  @name("SalesTransfersDetails")
  @Mapping.from(target, Form.sales_transfers_details)
  @Mapping.when(Form.sales_transfers, Operator.equals, true)
  sales_transfers_details?: string;

  @ns(Namespaces.n0)
  @name("RelatedForeignBusiness")
  @Mapping.from(target, Form.related_foreign_business)
  @Mapping.transform(yesNo)
  related_foreign_business: string;

  @ns(Namespaces.n0)
  @name("RelatedForeignBusinessDetails")
  @Mapping.from(target, Form.related_foreign_business_details)
  @Mapping.when(Form.related_foreign_business, Operator.equals, true)
  related_foreign_business_details?: string;

  @ns(Namespaces.n0)
  @name("ForeignInstitution")
  @Mapping.from(target, Form.foreign_institution)
  @Mapping.transform(yesNo)
  foreign_institution: string;

  @ns(Namespaces.n0)
  @name("ForeignInstitutionDetails")
  @Mapping.from(target, Form.foreign_institution_details)
  @Mapping.when(Form.foreign_institution, Operator.equals, true)
  foreign_institution_details?: string;

  @attribute
  @ns(Namespaces.n0)
  @name("FormVersion")
  form_versionAttribute: "1.0";
}
