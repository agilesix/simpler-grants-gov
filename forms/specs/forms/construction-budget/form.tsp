import "simpler-forms";
import "simpler-forms-sgg";
import "#forms/index.tsp";
import "#catalogue/index.tsp";
import "#questions/types/budget.tsp";
using SimplerForms;
namespace Forms.ConstructionBudget;

// Match the existing SF-424C currency inputs and calculated totals.
@pattern("^\\d{1,10}([.]\\d{2})?$")
@Meta.tag(Catalogue.Tag.money)
scalar EnteredAmount extends string;
@minValue(0)
@maxValue(100)
scalar FederalPercentage extends int32;
model CostLine {
  /** Enter the total cost for this classification. */
  @UI.label("Total Cost") estimatedCost?: EnteredAmount;

  /** Enter costs not allowable for participation for this classification. */
  @UI.label("Costs Not Allowable for Participation")
  nonAllowableCost?: EnteredAmount;

  /** Calculated as Total Cost minus Costs Not Allowable for Participation. Computed when the form is saved. */
  @UI.label("Total Allowable Costs (a - b)")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(CostLine.estimatedCost, CostLine.nonAllowableCost)
  allowableCost?: EnteredAmount;
}
model SubtotalBefore {
  /** Calculated from lines 1–11 when the form is saved. */
  @UI.label("Total Cost")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.sum(
    [ProjectCosts.administrationCost, CostLine.estimatedCost],
    [ProjectCosts.landCost, CostLine.estimatedCost],
    [ProjectCosts.relocationCost, CostLine.estimatedCost],
    [ProjectCosts.architecturalCost, CostLine.estimatedCost],
    [ProjectCosts.otherArchitecturalCost, CostLine.estimatedCost],
    [ProjectCosts.inspectionFeesCost, CostLine.estimatedCost],
    [ProjectCosts.siteWorkCost, CostLine.estimatedCost],
    [ProjectCosts.demolitionCost, CostLine.estimatedCost],
    [ProjectCosts.constructionCost, CostLine.estimatedCost],
    [ProjectCosts.equipmentCost, CostLine.estimatedCost],
    [ProjectCosts.miscellaneous, CostLine.estimatedCost]
  )
  estimatedCost?: Questions.Types.BudgetAmount;

  /** Calculated from lines 1–11 when the form is saved. */
  @UI.label("Costs Not Allowable for Participation")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.sum(
    [ProjectCosts.administrationCost, CostLine.nonAllowableCost],
    [ProjectCosts.landCost, CostLine.nonAllowableCost],
    [ProjectCosts.relocationCost, CostLine.nonAllowableCost],
    [ProjectCosts.architecturalCost, CostLine.nonAllowableCost],
    [ProjectCosts.otherArchitecturalCost, CostLine.nonAllowableCost],
    [ProjectCosts.inspectionFeesCost, CostLine.nonAllowableCost],
    [ProjectCosts.siteWorkCost, CostLine.nonAllowableCost],
    [ProjectCosts.demolitionCost, CostLine.nonAllowableCost],
    [ProjectCosts.constructionCost, CostLine.nonAllowableCost],
    [ProjectCosts.equipmentCost, CostLine.nonAllowableCost],
    [ProjectCosts.miscellaneous, CostLine.nonAllowableCost]
  )
  nonAllowableCost?: Questions.Types.BudgetAmount;

  /** Calculated from lines 1–11 when the form is saved. */
  @UI.label("Total Allowable Costs (a - b)")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(
    SubtotalBefore.estimatedCost,
    SubtotalBefore.nonAllowableCost
  )
  allowableCost?: Questions.Types.BudgetAmount;
}
model SubtotalAfter {
  /** Calculated from the subtotal and contingencies when the form is saved. */
  @UI.label("Total Cost")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.sum(
    [ProjectCosts.subtotalBeforeContingencies, SubtotalBefore.estimatedCost],
    [ProjectCosts.contingencies, CostLine.estimatedCost]
  )
  estimatedCost?: Questions.Types.BudgetAmount;

  /** Calculated from the subtotal and contingencies when the form is saved. */
  @UI.label("Costs Not Allowable for Participation")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.sum(
    [
      ProjectCosts.subtotalBeforeContingencies,
      SubtotalBefore.nonAllowableCost
    ],
    [ProjectCosts.contingencies, CostLine.nonAllowableCost]
  )
  nonAllowableCost?: Questions.Types.BudgetAmount;

  /** Calculated from the subtotal and contingencies when the form is saved. */
  @UI.label("Total Allowable Costs (a - b)")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(SubtotalAfter.estimatedCost, SubtotalAfter.nonAllowableCost)
  allowableCost?: Questions.Types.BudgetAmount;
}
model TotalProject {
  /** Calculated from the subtotal less program income when the form is saved. */
  @UI.label("Total Cost")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(
    [ProjectCosts.subtotalAfterContingencies, SubtotalAfter.estimatedCost],
    [ProjectCosts.programIncome, CostLine.estimatedCost]
  )
  estimatedCost?: Questions.Types.BudgetAmount;

  /** Calculated from the subtotal less program income when the form is saved. */
  @UI.label("Costs Not Allowable for Participation")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(
    [ProjectCosts.subtotalAfterContingencies, SubtotalAfter.nonAllowableCost],
    [ProjectCosts.programIncome, CostLine.nonAllowableCost]
  )
  nonAllowableCost?: Questions.Types.BudgetAmount;

  /** Calculated from the subtotal less program income when the form is saved. */
  @UI.label("Total Allowable Costs (a - b)")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.subtract(
    [ProjectCosts.subtotalAfterContingencies, SubtotalAfter.allowableCost],
    [ProjectCosts.programIncome, CostLine.allowableCost]
  )
  allowableCost?: Questions.Types.BudgetAmount;
}
model ProjectCosts {
  @UI.label("1. Administrative and legal expenses")
  administrationCost?: CostLine;

  @UI.label("2. Land, structures, rights-of-way, appraisals, etc.")
  landCost?: CostLine;

  @UI.label("3. Relocation expenses and payments") relocationCost?: CostLine;

  @UI.label("4. Architectural and engineering fees")
  architecturalCost?: CostLine;

  @UI.label("5. Other architectural and engineering fees")
  otherArchitecturalCost?: CostLine;

  @UI.label("6. Project inspection fees") inspectionFeesCost?: CostLine;
  @UI.label("7. Site work") siteWorkCost?: CostLine;
  @UI.label("8. Demolition and removal") demolitionCost?: CostLine;
  @UI.label("9. Construction") constructionCost?: CostLine;
  @UI.label("10. Equipment") equipmentCost?: CostLine;
  @UI.label("11. Miscellaneous") miscellaneous?: CostLine;

  @UI.label("12. Subtotal, lines 1-11")
  subtotalBeforeContingencies?: SubtotalBefore;

  @UI.label("13. Contingencies") contingencies?: CostLine;

  @UI.label("14. Subtotal, including contingencies")
  subtotalAfterContingencies?: SubtotalAfter;

  @UI.label("15. Project (program) income") programIncome?: CostLine;

  @UI.label("16. Total project costs, subtract line 15 from line 14")
  totalProjectCosts?: TotalProject;
}
@Meta.form(#{
  id: "construction-budget",
  formName: "Budget Information for Construction Programs (SF-424C)",
})
@GrantsGov.form(#{
  legacyFormId: 408,
  shortFormName: "SF424C_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "4040-0008",
  expirationDate: "2028-06-30",
})
model ConstructionBudget {
  /** Costs retain source classifications. Calculated fields are recomputed by the API on save. */
  @UI.label("Project Costs") projectCosts?: ProjectCosts;

  /** Consult the federal agency for its percentage share. */
  @UI.label("Federal Percentage Share")
  federalFundingPercentageShare?: FederalPercentage;

  /** Calculated from line 16c and the federal percentage share; computed on save. */
  @UI.label("Federal Share")
  @UI.readOnly
  @Meta.role(ResponseRole.calculatedOutput)
  @Formula.percentOf(
    [
      ConstructionBudget.projectCosts,
      ProjectCosts.totalProjectCosts,
      TotalProject.allowableCost
    ],
    ConstructionBudget.federalFundingPercentageShare
  )
  federalFundingShare?: Questions.Types.BudgetAmount;
}
