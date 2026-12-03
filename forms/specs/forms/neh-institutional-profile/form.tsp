import "simpler-forms";
import "@typespec/json-schema";
using SimplerForms;
namespace Forms.NehInstitution;
enum StaffBand {
  twoOrLess: "2 or less",
  threeToTen: "3 - 10",
  elevenToTwenty: "11 - 20",
  aboveTwenty: "above 20",
}

enum OperatingBudgetBand {
  below250k: "below $250,000",
  from250k: "$250,000 - $749,999",
  from750k: "$750,000 - $2,000,000",
  above2m: "above $2,000,000",
}

enum DaysOpenBand {
  lessThan119: "Less than 119",
  atLeast120: "120 or more",
}

model NehInstitutionInstitution {
  /** Select one option for your organization's operating budget. One selection is required. */
  @UI.label("1. Operating Budget: Indicate the size of the operating budget in the most recently completed fiscal year.")
  operating_budget_band: OperatingBudgetBand;

  /** Select one option for your organization's number of full time staff members. One selection is required. */
  @UI.label("2. Full-Time Staff: Indicate the number of full-time paid staff members.")
  full_time_staff_band: StaffBand;

  /** Select one option for your organization's number of part time staff members. One selection is required. */
  @UI.label("3. Part-Time Staff: Indicate the number of part-time paid staff members.")
  part_time_staff_band: StaffBand;

  /** Select one option for your organization's number of volunteers. One selection is required. */
  @UI.label("4. Volunteers: Indicate the number of volunteers.")
  volunteer_band: StaffBand;

  /** Select one option for the number of days your organization is open each year. One selection is required. */
  @UI.label("5. Days Open per Year")
  days_open_band: DaysOpenBand;
}
/** First-time NEH applicants also select the first-time program option. */
model NehInstitutionPreviousApplications {
  /** Indicate that this application is the first submitted by the organization to NEH. If you select this option, also indicate that this application is your organization's first to this NEH program. */
  @UI.label("This application is the first submitted by the organization to NEH.")
  @UI.widget(Rendering.Widget.Checkbox)
  first_neh_application?: boolean;

  /** Indicate that this application is the first submitted by the organization to this NEH program. */
  @UI.label("This application is the first submitted by the organization to this NEH program.")
  @UI.widget(Rendering.Widget.Checkbox)
  first_program_application?: boolean;
}
@@TypeSpec.JsonSchema.extension(
  NehInstitutionPreviousApplications,
  "allOf",
  #[
    #{
      `if`: #{
        properties: #{ first_neh_application: #{ `const`: true } },
        required: #["first_neh_application"],
      },
      then: #{
        properties: #{ first_program_application: #{ `const`: true } },
        required: #["first_program_application"],
      },
    }
  ]
);
@Meta.form(#{
  id: "neh-institutional-profile",
  formName: "NEH Institutional Profile",
})
@GrantsGov.form(#{
  legacyFormId: 417,
  shortFormName: "NEHInstitutionalProfile",
  formVersion: "1.0",
  agencyCode: "NEH",
  ombNumber: "3136-0134",
  expirationDate: "2027-10-31",
})
@UI.label("NEH Institutional Profile")
model InstitutionalProfile {
  @UI.label("Institutional characteristics")
  institution: NehInstitutionInstitution;

  @UI.label("Previous applications")
  previous_applications?: NehInstitutionPreviousApplications;
}
@@TypeSpec.JsonSchema.extension(
  NehInstitutionInstitution,
  "additionalProperties",
  false
);
@@TypeSpec.JsonSchema.extension(
  NehInstitutionPreviousApplications,
  "additionalProperties",
  false
);
@@TypeSpec.JsonSchema.extension(
  InstitutionalProfile,
  "additionalProperties",
  false
);
