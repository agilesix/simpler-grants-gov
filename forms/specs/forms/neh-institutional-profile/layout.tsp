import "simpler-forms";
import "./form.tsp";
using SimplerForms;
namespace Forms.NehInstitution;
@UI.layout(InstitutionalProfile)
model NehInstitutionLayout {
  /**
   * Answer for the grant applicant. If a parent organization applies on behalf
   * of another group, give information for the parent organization. If the
   * applicant is part of a larger organization, give information for the
   * applicant’s institutional unit.
   */
  @UI.field(InstitutionalProfile.institution) institution: {
    operating_budget_band: NehInstitutionInstitution.operating_budget_band;
    full_time_staff_band: NehInstitutionInstitution.full_time_staff_band;
    part_time_staff_band: NehInstitutionInstitution.part_time_staff_band;
    volunteer_band: NehInstitutionInstitution.volunteer_band;
    days_open_band: NehInstitutionInstitution.days_open_band;
  };

  @UI.field(InstitutionalProfile.previous_applications) previous_applications: {
    first_neh_application: NehInstitutionPreviousApplications.first_neh_application;
    first_program_application: NehInstitutionPreviousApplications.first_program_application;
  };
}
