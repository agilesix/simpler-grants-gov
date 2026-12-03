import "simpler-forms";
import "#mapping/targets.tsp";
import "#xsd/global-library.tsp";
import "./form.tsp";
import "@typespec/xml";
import "form-library-xml";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.HUD424B;
alias map = Mappings.Target.grantsGovXml;
@nsDeclarations
enum Namespaces {
  HUD_424B: "http://apply.grants.gov/forms/HUD_424B-V1.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}
@name("HUD_424B")
@ns(Namespaces.HUD_424B)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/HUD_424B-V1.0.xsd")
@Mapping.from(map, Forms.HUD424B.HUD424BAssurances)
model Root {
  @Mapping.from(map, Forms.HUD424B.HUD424BRepresentative.name)
  @name("AuthorizedRepresentative")
  authorizedRepresentative: CoverRepresentativeName;

  @Mapping.from(map, Forms.HUD424B.HUD424BRepresentative.title)
  @name("Title")
  title: string;

  @Mapping.from(map, Forms.HUD424B.HUD424BAssurances.organizationName)
  @name("OrganizationName")
  organizationName: string;

  @Mapping.from(map, Forms.HUD424B.HUD424BSubmission.signature)
  @name("Signature")
  signature: string;

  @Mapping.from(map, Forms.HUD424B.HUD424BSubmission.dateSigned)
  @name("DateSigned")
  dateSigned: plainDate;

  @attribute @name("FormVersion") formVersion: "1.0";
}

alias Name = Forms.HUD424B.CoverRepresentativeName;

@ns(XSD.GlobLib.Namespaces.globLib)
model CoverRepresentativeName {
  @Mapping.from(map, Name.prefix) @name("PrefixName") prefix?: string;
  @Mapping.from(map, Name.firstName) @name("FirstName") first: string;
  @Mapping.from(map, Name.middleName) @name("MiddleName") middle?: string;
  @Mapping.from(map, Name.lastName) @name("LastName") last: string;
  @Mapping.from(map, Name.suffix) @name("SuffixName") suffix?: string;
}
