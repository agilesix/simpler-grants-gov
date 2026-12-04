import "./form.tsp";

namespace Forms.SFLLL.Examples;

const registrant = #{
  name: #{ firstName: "Dana", lastName: "Whitfield" },
  address: #{
    street1: "1200 K Street NW",
    street2: "Suite 800",
    city: "Washington",
    state: Questions.Types.StateCode.DC,
    zipCode: "20005",
  },
};

/** A prime awardee's initial filing, with one individual performing services. */
const prime: SFLLL = #{
  federalAction: #{
    type: FederalActionType.grant,
    status: FederalActionStatus.initialAward,
  },
  report: #{ type: SFLLLReportType.initialFiling },
  reportingEntity: #{
    entityType: EntityType.prime,
    awardee: #{
      name: "Great Lakes Water Institute",
      address: #{
        street1: "300 Lakeshore Drive",
        city: "Milwaukee",
        state: Questions.Types.StateCode.WI,
        zipCode: "53202",
      },
      congressionalDistrict: "WI-004",
    },
  },
  federalAgency: "Environmental Protection Agency",
  federalProgramName: "Great Lakes Restoration",
  assistanceListingNumber: "66.469",
  federalActionNumber: "EPA-R5-GL2027-01",
  awardAmount: "500000.00",
  lobbyingRegistrant: registrant,
  individualsPerformingServices: #[
    #{ name: #{ firstName: "Dana", lastName: "Whitfield" } }
  ],
  signer: #{
    name: #{ firstName: "Marcus", lastName: "Lee" },
    title: "Executive Director",
    telephone: "414-555-0142",
  },
};

/** A subawardee's material change report, with two individuals performing services. */
const subawardee: SFLLL = #{
  federalAction: #{
    type: FederalActionType.cooperativeAgreement,
    status: FederalActionStatus.postAward,
  },
  report: #{
    type: SFLLLReportType.materialChange,
    materialChange: #{
      year: "2027",
      quarter: 2,
      lastReportDate: plainDate.fromISO("2027-01-15"),
    },
  },
  reportingEntity: #{
    entityType: EntityType.subawardee,
    tier: 1,
    awardee: #{
      name: "Harbor Analytics LLC",
      address: #{
        street1: "45 Pier Road",
        city: "Baltimore",
        state: Questions.Types.StateCode.MD,
      },
    },
    prime: #{
      name: "Chesapeake Research Consortium",
      address: #{
        street1: "645 Contees Wharf Road",
        city: "Edgewater",
        state: Questions.Types.StateCode.MD,
        zipCode: "21037",
      },
      congressionalDistrict: "MD-003",
    },
  },
  federalAgency: "Department of Commerce",
  lobbyingRegistrant: registrant,
  individualsPerformingServices: #[
    #{ name: #{ firstName: "Dana", lastName: "Whitfield" } },
    #{
      name: #{ prefix: "Ms.", firstName: "Priya", lastName: "Natarajan" },
      address: #{
        street1: "88 Market Street",
        city: "Annapolis",
        state: Questions.Types.StateCode.MD,
      },
    }
  ],
  signer: #{ name: #{ firstName: "Elena", lastName: "Ruiz" } },
};
