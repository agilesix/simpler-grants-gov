import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";

import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "#xsd/global-library.tsp";

import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;

/** AD_1052_2_0-V2.0.xsd */
namespace XSD.AD10522;

alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Transformation = Mappings.Transforms.Transformation;
alias Form = Forms.AD1052.AD1052;
alias Address = Questions.Types.Address;
alias Signer = Questions.Certifications.Signer;
alias GlobLib = XSD.GlobLib;

@nsDeclarations
enum Namespaces {
  AD_1052_2_0: "http://apply.grants.gov/forms/AD_1052_2_0-V2.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
  codes: "http://apply.grants.gov/system/UniversalCodes-V2.0",
}

@name("AD_1052_2_0")
@ns(Namespaces.AD_1052_2_0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/AD_1052_2_0-V2.0.xsd")
@Mapping.from(grantsGovXml, Form)
model Root {
  @Mapping.from(grantsGovXml, Form.fiscalYear)
  @name("FiscalYear")
  fiscalYear: string;

  @Mapping.from(grantsGovXml, Form.certificationType)
  @name("CertificationType")
  certificationType: string;

  @Mapping.from(grantsGovXml, Form.placesOfPerformance)
  @name("PlaceofPerformance")
  @maxItems(10)
  placeofPerformance?: PlaceofPerformance[];

  @Mapping.from(grantsGovXml, Form.workplacesNotIdentified)
  @Mapping.transform(Transformation.booleanToYesNo)
  @name("CheckWorkplaces")
  checkWorkplaces?: string;

  @Mapping.from(grantsGovXml, Form.organizationName)
  @name("AgencyName")
  agencyName: string;

  @Mapping.from(grantsGovXml, Form.projectName)
  @name("ProjectName")
  projectName: string;

  @Mapping.from(grantsGovXml, Signer.name)
  @name("AuthorizedRepresentative")
  authorizedRepresentative: GlobLib.HumanNameDataType;

  @Mapping.from(grantsGovXml, Signer.title)
  @name("Title")
  title: string;

  @Mapping.from(grantsGovXml, Signer.signature)
  @name("AORSignature")
  aorSignature: string;

  @Mapping.from(grantsGovXml, Signer.dateSigned)
  @name("DateSigned")
  dateSigned: plainDate;

  @attribute @name("FormVersion") formVersion: "2.0";
}

// One `PlaceofPerformance`: `AddressDataTypeV3`'s elements, in its order.
@ns(Namespaces.AD_1052_2_0)
model PlaceofPerformance {
  @Mapping.from(grantsGovXml, Address.street1)
  @name("Street1")
  street1: string;

  @Mapping.from(grantsGovXml, Address.street2)
  @name("Street2")
  street2?: string;

  @Mapping.from(grantsGovXml, Address.city)
  @name("City")
  city: string;

  @Mapping.from(grantsGovXml, Address.county)
  @name("County")
  county?: string;

  @Mapping.from(grantsGovXml, Address.country)
  @name("Country")
  country: string;

  @Mapping.from(grantsGovXml, Address.state)
  @name("State")
  state?: string;

  @Mapping.from(grantsGovXml, Address.province)
  @name("Province")
  province?: string;

  @Mapping.from(grantsGovXml, Address.zipCode)
  @name("ZipPostalCode")
  zipPostalCode?: string;
}
