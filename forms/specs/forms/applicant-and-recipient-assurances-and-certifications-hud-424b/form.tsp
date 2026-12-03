import "simpler-forms-sgg";
import "form-library-xml";
import "simpler-forms";
import "#forms/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/person/name.tsp";
import "#questions/person/title.tsp";
import "#questions/certification/index.tsp";
using SimplerForms;
using SimplerForms.Sgg;
namespace Forms.HUD424B;

/** Names supplied by the application cover use the same constrained answer types. */
model CoverRepresentativeName {
  @UI.readOnly @UI.label("Prefix") prefix?: Questions.People.NameParts.Prefix;

  @UI.readOnly
  @UI.label("First name")
  firstName: Questions.People.NameParts.FirstName;

  @UI.readOnly
  @UI.label("Middle name")
  middleName?: Questions.People.NameParts.MiddleName;

  @UI.readOnly
  @UI.label("Last name")
  lastName: Questions.People.NameParts.LastName;

  @UI.readOnly @UI.label("Suffix") suffix?: Questions.People.NameParts.Suffix;
}

// Values owned by the application cover remain separate from submission context.
model HUD424BRepresentative {
  @UI.label("Authorized Representative Name")
  name: CoverRepresentativeName;

  @UI.label("Title")
  @UI.readOnly
  title: Questions.People.PersonTitle;
}

model HUD424BSubmission {
  /** Completed Upon Submission to Grants.gov. */
  @UI.label("Signature")
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  @UI.readOnly
  signature?: Questions.Certifications.Signature;

  /** Completed Upon Submission to Grants.gov. */
  @UI.label("Date")
  @UI.widget(Rendering.Widget.Text)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  @UI.readOnly
  dateSigned?: plainDate;
}

@Meta.form(#{
  id: "applicant-and-recipient-assurances-and-certifications-hud-424b",
  formName: "Applicant and Recipient Assurances and Certifications (HUD-424B)",
})
@GrantsGov.form(#{
  legacyFormId: 808,
  shortFormName: "HUD_424B",
  formVersion: "1.0",
  agencyCode: "SGG",
  ombNumber: "2501-0044",
  expirationDate: "2027-02-28",
})
model HUD424BAssurances {
  /** Pre-populated from the SF-424. Review this supplied context; it is read-only. */
  @UI.label("Authorized Representative")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  authorizedRepresentative: HUD424BRepresentative;

  /** Pre-populated from the SF-424. */
  @UI.label("Applicant Organization")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  organizationName: Questions.Organizations.OrgName;

  /** Completed Upon Submission to Grants.gov. Preview values are illustrative, not an actual signature or submission. */
  @UI.label("Submission")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  submission?: HUD424BSubmission;
}
