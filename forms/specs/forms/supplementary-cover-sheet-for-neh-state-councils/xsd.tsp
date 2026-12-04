import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "./form.tsp";

using TypeSpec.Xml;
using SimplerForms;

namespace XSD.NehStateCouncils;

alias target = Mappings.Target.grantsGovXml;
alias F = Forms.NehStateCouncils;

@nsDeclarations
enum Namespaces {
  form: "http://apply.grants.gov/forms/SupplementaryCoverSheetforNEHStateCouncils-V1.0",
}

@name("SupplementaryCoverSheetforNEHStateCouncils")
@ns(Namespaces.form)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/SupplementaryCoverSheetforNEHStateCouncils-V1.0.xsd")
@Mapping.from(target, F.NehStateCouncilsForm)
model Root {
  @name("PDMajorField")
  @Mapping.from(target, F.ProjectDirector.majorField)
  @Mapping.match(F.directorDisciplineCodes)
  directorField: string;

  @name("OrganizationType")
  @Mapping.from(target, F.Institution.council)
  @Mapping.match(F.stateCouncilCodes)
  councilCode: string;

  @name("ApplicationInfoGroup")
  @Mapping.from(target, F.NehStateCouncilsForm.application)
  application: ApplicationInfoGroup;

  @attribute @name("FormVersion") version: "1.0";
}

@ns(Namespaces.form)
model ApplicationInfoGroup {
  @name("TypeofApplication")
  @Mapping.from(target, F.Application.type)
  type: string;

  @name("SupGrantNumber")
  @Mapping.from(target, F.Application.currentGrantNumbers)
  @Mapping.when(F.Application.type, Operator.equals, "Supplement")
  currentGrantNumbers?: string;

  @name("ProjFieldCode")
  @Mapping.from(target, F.ProjectFields.primary)
  @Mapping.match(F.projectDisciplineCodes)
  primary: string;

  @name("ProjFieldCode2")
  @Mapping.from(target, F.ProjectFields.secondary)
  @Mapping.match(F.projectDisciplineCodes)
  @Mapping.when(F.ProjectFields.primary, Operator.exists)
  secondary?: string;

  @name("ProjFieldCode3")
  @Mapping.from(target, F.ProjectFields.tertiary)
  @Mapping.match(F.projectDisciplineCodes)
  @Mapping.when(F.ProjectFields.primary, Operator.exists)
  @Mapping.when(F.ProjectFields.secondary, Operator.exists)
  tertiary?: string;
}
