import "simpler-forms";
using SimplerForms;
namespace Forms.AfriProjectType;

// These classification vocabularies are local to AFRI FID796/v2.0. Similar labels
// on other forms do not establish a shared semantic question.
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
