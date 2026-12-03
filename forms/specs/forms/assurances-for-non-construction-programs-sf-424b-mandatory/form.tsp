import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/certification/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/person/title.tsp";

using SimplerForms;

namespace Forms.SF424BMandatory;

/** The representative who certifies the assurances. */
model SF424BMandatoryRepresentative {
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  /** The application cover supplies the certifying official’s title. */
  @UI.label("Title of certifying official")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  title: Questions.People.PersonTitle;
}

@Meta.form(#{
  id: "assurances-for-non-construction-programs-sf-424b-mandatory",
  formName: "ASSURANCES - NON-CONSTRUCTION PROGRAMS",
})
@GrantsGov.form(#{
  legacyFormId: 328,
  shortFormName: "Mandatory_SF424B",
  formVersion: "1.1",
  agencyCode: "SGG",
  ombNumber: "4040-0007",
  expirationDate: "2028-07-31",
})
model SF424BMandatory {
  /** The certifying official’s signature and title. */
  @UI.label("Authorized Representative")
  authorizedRepresentative: SF424BMandatoryRepresentative;

  /** The application cover supplies the applicant organization’s name. */
  @UI.label("Applicant organization")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  applicantOrganizationName: Questions.Organizations.OrgName;

  /** Completed on submission to Grants.gov. */
  @UI.label("Date submitted")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  submittedDate?: Questions.Certifications.DateSigned;
}
