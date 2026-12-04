import "#questions/certification/index.tsp";
import "./form.tsp";

namespace Forms.SF424BIndividual;

@@example(
  SF424BIndividual,
  #{
    authorizedRepresentative: #{
      signature: "Jordan Lee",
      title: "Executive Director",
    },
    applicantName: "Avery Example",
    submittedDate: Questions.Certifications.DateSigned.fromISO("2026-10-24"),
  },
  #{
    title: "Completed context example",
    description: "Synthetic applicant answers, signature and submission date.",
  }
);

@@example(
  SF424BIndividual,
  #{
    authorizedRepresentative: #{
      signature: "Morgan Patel",
      title: "Authorized Certifying Official",
    },
    applicantName: "Taylor Sample",
    submittedDate: Questions.Certifications.DateSigned.fromISO("2026-10-25"),
  },
  #{
    title: "Second completed context example",
    description: "A second set of values for checking the XML mapping.",
  }
);
