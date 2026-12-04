import "./form.tsp";

namespace Forms.HUDDisclosureReport.Examples;

const applicant = #{
  uei: "ABCDEFGHJKLM",
  name: "Riverside Housing Authority",
  address: #{
    street1: "200 Main Street",
    city: "Dayton",
    county: "Montgomery",
    state: Questions.Types.StateCode.OH,
    zipCode: "45402",
    country: Questions.Types.CountryCode.USA,
  },
  phone: "937-555-0100",
  ein: "311234567",
};

/** An applicant below the $200,000 threshold, who skips Parts II and III. */
const belowThreshold: HUDDisclosureReport = #{
  reportType: ReportType.initial,
  applicant: applicant,
  project: #{
    programName: "Community Development Block Grant",
    requestedAmount: "150000.00",
    name: "Eastside Senior Center Repairs",
    address: #{
      street1: "45 Oak Avenue",
      city: "Dayton",
      state: Questions.Types.StateCode.OH,
      zipCode: "45403",
      country: Questions.Types.CountryCode.USA,
    },
  },
  thresholds: #{ specificProject: true, exceeds200000: false },
};

/** An applicant above the threshold, with other assistance and interested parties. */
const fullDisclosure: HUDDisclosureReport = #{
  reportType: ReportType.update,
  applicant: applicant,
  project: #{
    programName: "HOME Investment Partnerships Program",
    requestedAmount: "1250000.00",
    name: "RFP No. 2027-14 Riverfront Apartments",
    address: #{
      street1: "10 River Road",
      street2: "Building B",
      city: "Dayton",
      state: Questions.Types.StateCode.OH,
      zipCode: "45402",
      country: Questions.Types.CountryCode.USA,
    },
  },
  thresholds: #{ specificProject: true, exceeds200000: true },
  otherGovernmentAssistance: #{
    sources: #[
      #{
        agencyName: "Ohio Housing Finance Agency",
        agencyAddress: #{
          street1: "2000 Broad Street",
          city: "Columbus",
          state: Questions.Types.StateCode.OH,
          zipCode: "43215",
          country: Questions.Types.CountryCode.USA,
        },
        type: "Tax credit",
        amount: "800000.00",
        expectedUse: "Total structure",
      }
    ],
  },
  interestedParties: #{
    organizations: #[
      #{
        name: "Miami Valley Builders LLC",
        uei: "MNPQRSTUVWXY",
        participationType: "Contractor",
        amount: "900000.00",
        percent: "72",
      }
    ],
    persons: #[
      #{
        name: "Okafor, Grace",
        city: "Dayton",
        participationType: "Investor",
        amount: "60000.00",
        percent: "4.8",
      }
    ],
  },
};
