import "./form.tsp";

namespace Forms.DisclosureOfForeignRelationships;

@@example(
  ForeignRelationshipsForm,
  #{
    applicant_name: "Example Research Cooperative",
    ein: "12-3456789",
    foreign_talent_recruitment: false,
    foreign_funding: false,
    foreign_owned: false,
    wholly_foreign_owned: false,
    venture_capital: true,
    foreign_affiliation: ForeignAffiliationAnswer.unable,
    foreign_affiliation_details: "Example Fund holds 5% of the organization through equity. The applicant could not determine whether the fund has a covered foreign affiliation.",
    sales_transfers: false,
    related_foreign_business: false,
    foreign_institution: false,
  },
  #{
    title: "Foreign affiliation cannot be determined",
    description: "Illustrative application cover and a required explanation for an investment.",
  }
);
