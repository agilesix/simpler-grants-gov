import "simpler-forms";
import "@typespec/json-schema";
import "./classifications.tsp";
using SimplerForms;
namespace Forms.AfriProjectType;

/** Select the project and grant type for an Agriculture and Food Research Initiative application. */
@Meta.form(#{ id: "afri-project-type", formName: "AFRI PROJECT TYPE" })
@GrantsGov.form(#{
  legacyFormId: 796,
  shortFormName: "AFRI_Project_Type_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "0524-0039",
  expirationDate: "2025-08-31",
})
model AfriProjectType {
  /** One selection is required. */
  @UI.label("Project Type")
  @UI.widget(Rendering.Widget.Radio)
  projectType: ProjectType;

  @UI.label("Grant Type")
  grant: Grant;
}

model Grant {
  /** One selection is required. */
  @UI.label("Grant Type")
  @UI.widget(Rendering.Widget.Radio)
  type: GrantType;

  /** Select one option. */
  @UI.label("FASE Type")
  @UI.widget(Rendering.Widget.Radio)
  @Validation.requiredWhen(
    Grant.type,
    "Food and Agriculture Science Enhancement (FASE)"
  )
  @UI.enabledWhen(Grant.type, "Food and Agriculture Science Enhancement (FASE)")
  faseType?: FaseType;

  /** Select one option. */
  @UI.label("Strengthening Type")
  @UI.widget(Rendering.Widget.Radio)
  @UI.enabledWhen(Grant.faseType, "Strengthening")
  strengtheningType?: StrengtheningType;

  /** Insert the name of the "Other" Grant Type. (Refer to the funding opportunity for available options to this field.) */
  @UI.label("Other Description")
  @Validation.requiredWhen(Grant.type, "Other")
  @UI.enabledWhen(Grant.type, "Other")
  @minLength(1)
  @maxLength(60)
  otherDescription?: string;
}

// The two answers must still be active when the applicant switches grant type.
@@TypeSpec.JsonSchema.extension(
  Grant,
  "allOf",
  #[
    #{
      `if`: #{
        properties: #{
          type: #{ `const`: "Food and Agriculture Science Enhancement (FASE)" },
          fase_type: #{ `const`: "Strengthening" },
        },
        required: #["type", "fase_type"],
      },
      then: #{ required: #["strengthening_type"] },
    }
  ]
);
