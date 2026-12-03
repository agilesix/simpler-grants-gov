import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "#mapping/transforms.tsp";
import "./form.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.ConstructionBudget;
alias map = Mappings.Target.grantsGovXml;
alias currencyFormat = Mappings.Transforms.Transformation.currencyFormat;
alias Form = Forms.ConstructionBudget;
@nsDeclarations
enum Namespaces {
  budget: "http://apply.grants.gov/forms/SF424C_2_0-V2.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}
@ns(Namespaces.budget)
model CostLine {
  @Mapping.from(map, Form.CostLine.estimatedCost)
  @Mapping.transform(currencyFormat)
  @name("BudgetEstimatedCostAmount")
  estimatedCost?: decimal;

  @Mapping.from(map, Form.CostLine.nonAllowableCost)
  @Mapping.transform(currencyFormat)
  @name("BudgetNonAllowableCostAmount")
  nonAllowableCost?: decimal;

  @Mapping.from(map, Form.CostLine.allowableCost)
  @Mapping.transform(currencyFormat)
  @name("BudgetTotalAllowableCostAmount")
  allowableCost?: decimal;
}
@ns(Namespaces.budget)
model CostTotal<
  Estimated extends TypeSpec.Reflection.ModelProperty,
  NonAllowable extends TypeSpec.Reflection.ModelProperty,
  Allowable extends TypeSpec.Reflection.ModelProperty
> {
  @Mapping.from(map, Estimated)
  @Mapping.transform(currencyFormat)
  @name("BudgetEstimatedCostAmount")
  estimatedCost?: decimal;

  @Mapping.from(map, NonAllowable)
  @Mapping.transform(currencyFormat)
  @name("BudgetNonAllowableCostAmount")
  nonAllowableCost?: decimal;

  @Mapping.from(map, Allowable)
  @Mapping.transform(currencyFormat)
  @name("BudgetTotalAllowableCostAmount")
  allowableCost?: decimal;
}
@ns(Namespaces.budget)
model ProjectCosts {
  @Mapping.from(map, Form.ProjectCosts.administrationCost)
  @name("AdministrationCost")
  administrationCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.landCost)
  @name("LandCost")
  landCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.relocationCost)
  @name("RelocationCost")
  relocationCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.architecturalCost)
  @name("ArchitecturalCost")
  architecturalCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.otherArchitecturalCost)
  @name("OtherArchitecturalCost")
  otherArchitecturalCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.inspectionFeesCost)
  @name("InspectionFeesCost")
  inspectionFeesCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.siteWorkCost)
  @name("SiteWorkCost")
  siteWorkCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.demolitionCost)
  @name("DemolitionCost")
  demolitionCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.constructionCost)
  @name("ConstructionCost")
  constructionCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.equipmentCost)
  @name("EquipmentCost")
  equipmentCost?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.miscellaneous)
  @name("Miscellaneous")
  miscellaneous?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.subtotalBeforeContingencies)
  @Mapping.required
  @name("CostSubtotalBeforeContingencies")
  subtotalBeforeContingencies: CostTotal<
    Form.SubtotalBefore.estimatedCost,
    Form.SubtotalBefore.nonAllowableCost,
    Form.SubtotalBefore.allowableCost
  >;

  @Mapping.from(map, Form.ProjectCosts.contingencies)
  @name("Contingencies")
  contingencies?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.subtotalAfterContingencies)
  @Mapping.required
  @name("CostSubtotalAfterContingencies")
  subtotalAfterContingencies: CostTotal<
    Form.SubtotalAfter.estimatedCost,
    Form.SubtotalAfter.nonAllowableCost,
    Form.SubtotalAfter.allowableCost
  >;

  @Mapping.from(map, Form.ProjectCosts.programIncome)
  @name("ProgramIncome")
  programIncome?: CostLine;

  @Mapping.from(map, Form.ProjectCosts.totalProjectCosts)
  @name("TotalProjectCosts")
  totalProjectCosts?: CostTotal<
    Form.TotalProject.estimatedCost,
    Form.TotalProject.nonAllowableCost,
    Form.TotalProject.allowableCost
  >;
}
@name("SF424C_2_0")
@ns(Namespaces.budget)
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/SF424C_2_0-V2.0.xsd")
@Mapping.from(map, Form.ConstructionBudget)
model Root {
  @Mapping.from(map, Form.ConstructionBudget.projectCosts)
  @name("ProjectCosts")
  projectCosts?: ProjectCosts;

  @Mapping.from(map, Form.ConstructionBudget.federalFundingPercentageShare)
  @name("FederalFundingPercentageShareValue")
  federalFundingPercentageShare?: int32;

  @Mapping.from(map, Form.ConstructionBudget.federalFundingShare)
  @Mapping.transform(currencyFormat)
  @name("FederalFundingShareValue")
  federalFundingShare?: decimal;

  @attribute @name("programType") programType: "Construction";
  @attribute @name("FormVersion") formVersion: "2.0";
}
