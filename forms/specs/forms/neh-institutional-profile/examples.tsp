import "./form.tsp";

namespace Forms.NehInstitution;

@@example(
  InstitutionalProfile,
  #{
    institution: #{
      operating_budget_band: OperatingBudgetBand.below250k,
      full_time_staff_band: StaffBand.twoOrLess,
      part_time_staff_band: StaffBand.threeToTen,
      volunteer_band: StaffBand.elevenToTwenty,
      days_open_band: DaysOpenBand.lessThan119,
    },
    previous_applications: #{
      first_neh_application: true,
      first_program_application: true,
    },
  },
  #{ title: "First application to NEH" }
);
