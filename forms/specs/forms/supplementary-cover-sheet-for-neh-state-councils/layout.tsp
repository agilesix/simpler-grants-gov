import "simpler-forms";
import "./form.tsp";

using SimplerForms;

namespace Forms.NehStateCouncils;

@UI.layout(NehStateCouncilsForm)
model NehStateCouncilsLayout {
  /** The Office of Management and Budget (OMB) requires federal agencies to supply information on the time needed to complete forms and also to invite comments on the paperwork burden. NEH estimates that on average it takes 10 minutes to complete this form. This estimate includes time for reviewing instructions; researching, gathering, and maintaining the information needed; and completing and reviewing the form. You may send any comments regarding the estimated completion time or any other aspect of this application, including suggestions for reducing the completion time, to the PRA Officer at pra\@neh.gov. According to the Paperwork Reduction Act of 1995, no persons are required to respond to a collection of information unless it displays a valid OMB number. */
  @UI.label("Public Burden Statement")
  burden: {};

  @UI.field(NehStateCouncilsForm.projectDirector)
  projectDirector: {
    majorField: ProjectDirector.majorField;
  };

  @UI.field(NehStateCouncilsForm.institution)
  institution: {
    council: Institution.council;
  };

  @UI.field(NehStateCouncilsForm.application)
  application: {
    type: Application.type;
    currentGrantNumbers: Application.currentGrantNumbers;

    @UI.field(Application.fields)
    fields: {
      primary: ProjectFields.primary;

      @UI.label("Additional project fields")
      @UI.hiddenWhen(ProjectFields.primary, "")
      additionalFields: {
        secondary: ProjectFields.secondary;
        tertiary: ProjectFields.tertiary;
      };
    };
  };
}
