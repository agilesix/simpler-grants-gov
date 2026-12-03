import "simpler-forms";
import "./form.tsp";
using SimplerForms;
namespace Forms.ConstructionBudget;
@UI.layout(ConstructionBudget)
model ConstructionBudgetLayout {
  /**
   * Enter amounts in dollars. Calculated amounts update when the form is saved.
   * Some programs require additional calculations to determine eligible federal costs. Follow the awarding agency’s instructions.
   */
  @UI.field(ConstructionBudget.projectCosts)
  projectCosts: {
    administrationCost: ProjectCosts.administrationCost;
    landCost: ProjectCosts.landCost;
    relocationCost: ProjectCosts.relocationCost;
    architecturalCost: ProjectCosts.architecturalCost;
    otherArchitecturalCost: ProjectCosts.otherArchitecturalCost;
    inspectionFeesCost: ProjectCosts.inspectionFeesCost;
    siteWorkCost: ProjectCosts.siteWorkCost;
    demolitionCost: ProjectCosts.demolitionCost;
    constructionCost: ProjectCosts.constructionCost;
    equipmentCost: ProjectCosts.equipmentCost;
    miscellaneous: ProjectCosts.miscellaneous;
    subtotalBeforeContingencies: ProjectCosts.subtotalBeforeContingencies;
    contingencies: ProjectCosts.contingencies;
    subtotalAfterContingencies: ProjectCosts.subtotalAfterContingencies;
    programIncome: ProjectCosts.programIncome;
    totalProjectCosts: ProjectCosts.totalProjectCosts;
  };

  @UI.label("Federal Funding") funding: {
    federalFundingPercentageShare: ConstructionBudget.federalFundingPercentageShare;
    federalFundingShare: ConstructionBudget.federalFundingShare;
  };
}
