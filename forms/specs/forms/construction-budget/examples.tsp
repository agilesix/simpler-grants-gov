import "./form.tsp";

namespace Forms.ConstructionBudget;

@@example(
  ConstructionBudget,
  #{
    projectCosts: #{
      administrationCost: #{
        estimatedCost: "100",
        nonAllowableCost: "20",
        allowableCost: "80",
      },
      subtotalBeforeContingencies: #{
        estimatedCost: "100",
        nonAllowableCost: "20",
        allowableCost: "80",
      },
      subtotalAfterContingencies: #{
        estimatedCost: "100",
        nonAllowableCost: "20",
        allowableCost: "80",
      },
      totalProjectCosts: #{
        estimatedCost: "100",
        nonAllowableCost: "20",
        allowableCost: "80",
      },
    },
    federalFundingPercentageShare: 50,
    federalFundingShare: "40",
  }
);
