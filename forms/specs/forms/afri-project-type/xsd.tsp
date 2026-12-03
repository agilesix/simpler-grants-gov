import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "./form.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.AfriProjectType;

alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Form = Forms.AfriProjectType.AfriProjectType;
alias Answer = Forms.AfriProjectType.Grant;

@nsDeclarations
enum Namespaces {
  AFRI_Project_Type_2_0: "http://apply.grants.gov/forms/AFRI_Project_Type_2_0-V2.0",
}

@name("AFRI_Project_Type_2_0")
@ns(Namespaces.AFRI_Project_Type_2_0)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/AFRI_Project_Type_2_0-V2.0.xsd")
@Mapping.from(grantsGovXml, Form)
model Root {
  @name("ProjectType")
  @Mapping.from(grantsGovXml, Form.projectType)
  projectType: ProjectType;

  @name("GrantType_Group")
  @Mapping.from(grantsGovXml, Form.grant)
  grant: GrantTypeGroup;

  @attribute @name("FormVersion") formVersion: "2.0";
}

@ns(Namespaces.AFRI_Project_Type_2_0)
model GrantTypeGroup {
  @name("GrantType")
  @Mapping.from(grantsGovXml, Answer.type)
  type: GrantType;

  @name("FASEType")
  @Mapping.when(
    Answer.type,
    Operator.equals,
    "Food and Agriculture Science Enhancement (FASE)"
  )
  @Mapping.from(grantsGovXml, Answer.faseType)
  faseType?: FaseType;

  @name("StrengtheningType")
  @Mapping.when(
    Answer.type,
    Operator.equals,
    "Food and Agriculture Science Enhancement (FASE)"
  )
  @Mapping.when(Answer.faseType, Operator.equals, "Strengthening")
  @Mapping.from(grantsGovXml, Answer.strengtheningType)
  strengtheningType?: StrengtheningType;

  @name("OtherDescription")
  @Mapping.when(Answer.type, Operator.equals, "Other")
  @Mapping.from(grantsGovXml, Answer.otherDescription)
  @minLength(0)
  @maxLength(60)
  otherDescription?: string;
}

enum ProjectType {
  Research: "Research",
  Education: "Education",
  Extension: "Extension",
  Integrated: "Integrated",
}

enum GrantType {
  Standard: "Standard",
  CoordinatedAgriculturalProjectCAP: "Coordinated Agricultural Project (CAP)",
  PlanningCoordination: "Planning / Coordination",
  Conference: "Conference",
  FoodandAgricultureScienceEnhancementFASE: "Food and Agriculture Science Enhancement (FASE)",
  Other: "Other",
}

enum FaseType {
  PredoctoralFellowship: "Predoctoral Fellowship",
  PostdoctoralFellowship: "Postdoctoral Fellowship",
  NewInvestigatorSeed: "New Investigator Seed",
  NewInvestigatorStandard: "New Investigator Standard",
  Strengthening: "Strengthening",
}

enum StrengtheningType {
  Sabbatical: "Sabbatical",
  Equipment: "Equipment",
  NewInvestigatorStrengtheningSeed: "New Investigator Strengthening Seed",
  NewInvestigatorStrengtheningStandard: "New Investigator Strengthening Standard",
  StrengtheningSeed: "Strengthening Seed",
  StrengtheningStandard: "Strengthening Standard",
  StrengtheningCAP: "Strengthening CAP",
  StrengtheningConference: "Strengthening Conference",
}
