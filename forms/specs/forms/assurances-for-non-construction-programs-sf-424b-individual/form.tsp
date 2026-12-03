import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/certification/index.tsp";
import "#questions/person/title.tsp";

using SimplerForms;

namespace Forms.SF424BIndividual;

/** Individual applicant name; the legacy XML name does not make this an organization identity. */
@minLength(1)
@maxLength(60)
scalar ApplicantName extends string;

/** The representative who certifies the assurances. */
model SF424BIndividualRepresentative {
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  /** Enter the title of the official certifying that the applicant will comply with the requirements set forth in this assurance form. This field is required. */
  @UI.label("Title of certifying official")
  @UI.widget(Rendering.Widget.Text)
  title: Questions.People.PersonTitle;
}

@Meta.form(#{
  id: "assurances-for-non-construction-programs-sf-424b-individual",
  formName: "ASSURANCES - NON-CONSTRUCTION PROGRAMS",
})
@GrantsGov.form(#{
  legacyFormId: 521,
  shortFormName: "Individual_SF424B",
  formVersion: "1.1",
  agencyCode: "SGG",
  ombNumber: "4040-0007",
  expirationDate: "2028-07-31",
})
model SF424BIndividual {
  /** The certifying official’s signature and title. */
  @UI.label("Authorized Representative")
  authorizedRepresentative: SF424BIndividualRepresentative;

  /** Enter the name of the applicant. This field is required. */
  @UI.label("Applicant name")
  @UI.widget(Rendering.Widget.Text)
  applicantName: ApplicantName;

  /** Completed on submission to Grants.gov. */
  @UI.label("Date submitted")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  submittedDate?: Questions.Certifications.DateSigned;
}
