import "./form.tsp";

namespace Forms.LobbyingDisclosure;

@@example(
  LobbyingDisclosure,
  #{
    actionType: ActionType.Grant,
    actionStatus: ActionStatus.InitialAward,
    reportType: ReportType.InitialFiling,
    reporting: #{
      classification: EntityClassification.Prime,
      entity: #{
        organization: "Demonstration Organization",
        address: #{
          street1: "100 Grant Avenue",
          city: "Denver",
          state: Questions.Types.StateCode.CO,
          zipCode: "80202",
        },
      },
    },
    federalAgency: "Demonstration Agency",
    registrant: #{ name: #{ firstName: "Morgan", lastName: "Registrant" } },
    individuals: #[#{ name: #{ firstName: "Avery", lastName: "Specialist" } }],
    certifyingOfficial: #{
      name: #{ firstName: "Casey", lastName: "Official" },
    },
    submission: #{
      signature: "DEMO ONLY - no signature or submission performed",
      date: Questions.Certifications.DateSigned.fromISO("2026-01-01"),
    },
  },
  #{
    title: "Prime recipient filing an initial report",
    description: "Synthetic answers for the Prime and Initial Filing branches.",
  }
);
