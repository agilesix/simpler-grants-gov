import "./form.tsp";
import "./classifications.tsp";

namespace Forms.AfriProjectType;

@@example(
  AfriProjectType,
  #{ projectType: ProjectType.Research, grant: #{ type: GrantType.Standard } },
  #{
    title: "Standard research project",
    description: "The two required classifications; inactive grant details are absent.",
  }
);

@@example(
  AfriProjectType,
  #{
    projectType: ProjectType.Integrated,
    grant: #{
      type: GrantType.FoodandAgricultureScienceEnhancementFASE,
      faseType: FaseType.Strengthening,
      strengtheningType: StrengtheningType.Equipment,
    },
  },
  #{
    title: "FASE Strengthening Equipment",
    description: "Conditional subtype and further Strengthening type. Integrated guidance requires at least two source components; this answer does not establish eligibility.",
  }
);

@@example(
  AfriProjectType,
  #{
    projectType: ProjectType.Extension,
    grant: #{
      type: GrantType.Other,
      otherDescription: "Community partnership award",
    },
  },
  #{
    title: "Other grant mechanism",
    description: "The Other mechanism requires its source-defined description; consult the announcement for available options.",
  }
);

@@example(
  AfriProjectType,
  #{
    projectType: ProjectType.Research,
    grant: #{
      type: GrantType.Standard,
      faseType: FaseType.Strengthening,
      strengtheningType: StrengtheningType.Sabbatical,
      otherDescription: "Retained prior mechanism",
    },
  },
  #{
    title: "Retained inactive details",
    description: "The example includes inactive FASE and Other answers. XML writes only the current grant type.",
  }
);
