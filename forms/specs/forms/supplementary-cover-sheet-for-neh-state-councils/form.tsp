import "simpler-forms";
import "form-library-xml";
import "simpler-forms-sgg";
import "#forms/index.tsp";
import "./classifications.tsp";

using SimplerForms;

namespace Forms.NehStateCouncils;

enum ApplicationType {
  New,
  Supplement,
}

model ProjectDirector {
  /** Select the humanities field that most closely matches the project director’s major field of study. */
  @UI.label("Major Field of Study")
  @UI.widget(Rendering.Widget.Select)
  majorField: DirectorDiscipline;
}

model Institution {
  /** Select the council that best describes your institution. */
  @UI.label("Organization Type")
  @UI.widget(Rendering.Widget.Select)
  council: StateCouncil;
}

model ProjectFields {
  /** Select the humanities field that most closely matches the project. */
  @UI.label("Primary field")
  @UI.widget(Rendering.Widget.Select)
  primary: ProjectDiscipline;

  /** Select a second humanities field after choosing the primary field. */
  @UI.label("Secondary field")
  @UI.widget(Rendering.Widget.Select)
  secondary?: ProjectDiscipline;

  /** Select a third humanities field after choosing the secondary field. */
  @UI.label("Tertiary field")
  @UI.widget(Rendering.Widget.Select)
  @UI.hiddenWhen(ProjectFields.secondary, "")
  tertiary?: ProjectDiscipline;
}

model Application {
  /** Select either New or Supplement to identify the application type. One selection is required. */
  @UI.label("Type of Application")
  @UI.widget(Rendering.Widget.Radio)
  type: ApplicationType;

  /** If this application is a supplement, enter the current grant number or numbers. */
  @UI.label("Current grant numbers")
  @UI.enabledWhen(Application.type, ApplicationType.Supplement)
  @Validation.requiredWhen(Application.type, ApplicationType.Supplement)
  @minLength(1)
  @maxLength(50)
  currentGrantNumbers?: string;

  @UI.label("Project fields")
  fields: ProjectFields;
}

@Meta.form(#{
  id: "supplementary-cover-sheet-for-neh-state-councils",
  formName: "Supplementary Cover Sheet for NEH State Councils",
})
@GrantsGov.form(#{
  legacyFormId: 518,
  shortFormName: "SupplementaryCoverSheetforNEHStateCouncils",
  formVersion: "1.0",
  agencyCode: "SGG",
  ombNumber: "3136-0134",
  expirationDate: "2027-10-31",
})
model NehStateCouncilsForm {
  @UI.label("Project Director") projectDirector: ProjectDirector;
  @UI.label("Institution Information") institution: Institution;
  @UI.label("Application Information") application: Application;
}
