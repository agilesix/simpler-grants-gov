import "#questions/certification/index.tsp";
import "./form.tsp";

namespace Forms.SF424DMandatory;

@@example(
  SF424DMandatory,
  #{
    authorizedRepresentative: #{
      signature: "Jordan Lee",
      title: "Executive Director",
    },
    applicantOrganizationName: "Example Research Institute",
    submittedDate: Questions.Certifications.DateSigned.fromISO("2026-10-24"),
  },
  #{
    title: "Completed context example",
    description: "Synthetic answers from the cover and submission.",
  }
);

@@example(
  SF424DMandatory,
  #{
    authorizedRepresentative: #{
      signature: "Morgan Patel",
      title: "Authorized Certifying Official",
    },
    applicantOrganizationName: "Example Community Organization",
    submittedDate: Questions.Certifications.DateSigned.fromISO("2026-10-25"),
  },
  #{
    title: "Second completed context example",
    description: "A second set of values for checking the XML mapping.",
  }
);
