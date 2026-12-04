import "./form.tsp";

namespace Forms.ForeignRelationships.Examples;

/** A small business with nothing to disclose. */
const nothingToDisclose: ForeignRelationships = #{
  organizationName: "Prairie Sensors, Inc.",
  ein: "123456789",
  disclosures: #{
    talentRecruitment: #{ answer: false },
    foreignFunding: #{ answer: false },
    foreignOwned: #{ answer: false },
    whollyForeignOwned: #{ answer: false },
    ventureCapital: #{ answer: false },
    salesTransfers: #{ answer: false },
    relatedForeignBusiness: #{ answer: false },
    foreignInstitution: #{ answer: false },
  },
};

/** A small business that answers Yes to every question, and can't tell for question 5a. */
const everyDisclosure: ForeignRelationships = #{
  organizationName: "Harbor Robotics LLC",
  ein: "987654321",
  disclosures: #{
    talentRecruitment: #{
      answer: true,
      details: "Jane Doe, covered individual: Example Talent Program.",
    },
    foreignFunding: #{
      answer: true,
      details: "Harbor Robotics GmbH, 1 Hafenstrasse, Hamburg, Germany: subsidiary.",
    },
    foreignOwned: #{
      answer: true,
      details: "Example State Enterprise: contractual supply agreement for sensor parts.",
    },
    whollyForeignOwned: #{ answer: true, details: "Germany." },
    ventureCapital: #{
      answer: true,
      foreignAffiliation: ForeignAffiliation.unableToDetermine,
      details: "Example Ventures LP: 12% ownership, equity investment.",
    },
    salesTransfers: #{
      answer: true,
      details: "Example Institute, 5 Example Road, Example City, Example Country.",
    },
    relatedForeignBusiness: #{
      answer: true,
      details: "Harbor Offshore Ltd.: offshore entity, holds patents, Example Country.",
    },
    foreignInstitution: #{
      answer: true,
      details: "John Roe, officer: Example University, Example Country.",
    },
  },
};
