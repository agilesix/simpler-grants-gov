import "./form.tsp";

namespace Forms.NehStateCouncils;

@@example(
  NehStateCouncilsForm,
  #{
    projectDirector: #{ majorField: "Other: Digital Humanities" },
    institution: #{ council: "Maine Humanities Council" },
    application: #{
      type: ApplicationType.Supplement,
      currentGrantNumbers: "EXAMPLE-2027-01",
      fields: #{
        primary: "History: U.S. History",
        secondary: "Arts: General",
        tertiary: "Literature: American Literature",
      },
    },
  },
  #{ title: "Sample supplement with three project fields" }
);
