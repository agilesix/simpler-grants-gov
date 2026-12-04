import "./form.tsp";

namespace Forms.HUD424B;

@@example(
  HUD424BAssurances,
  #{
    authorizedRepresentative: #{
      name: #{ firstName: "Jordan", lastName: "Lee" },
      title: "Executive Director",
    },
    organizationName: "Illustrative Housing Services",
    submission: #{
      signature: "ILLUSTRATIVE SUBMISSION CONTEXT",
      dateSigned: plainDate.fromISO("2026-10-25"),
    },
  },
  #{
    title: "Required illustrative cover and submission context",
    description: "Synthetic review context. This preview does not populate, certify, sign or submit an application.",
  }
);
@@example(
  HUD424BAssurances,
  #{
    authorizedRepresentative: #{
      name: #{
        prefix: "Dr.",
        firstName: "Morgan",
        middleName: "Alex",
        lastName: "Patel",
        suffix: "Jr.",
      },
      title: "Authorized Representative",
    },
    organizationName: "Illustrative Community Housing",
    submission: #{
      signature: "ILLUSTRATIVE SUBMISSION CONTEXT",
      dateSigned: plainDate.fromISO("2026-10-25"),
    },
  },
  #{
    title: "All optional name parts supplied",
    description: "Entirely illustrative supplied context, including optional name parts. No additional consent answer is invented.",
  }
);
