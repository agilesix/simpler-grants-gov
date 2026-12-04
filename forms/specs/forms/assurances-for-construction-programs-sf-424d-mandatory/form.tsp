import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/certification/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/person/title.tsp";

using SimplerForms;

namespace Forms.SF424DMandatory;

/** The representative who certifies the assurances. */
model SF424DMandatoryRepresentative {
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
  id: "assurances-for-construction-programs-sf-424d-mandatory",
  formName: "ASSURANCES - CONSTRUCTION PROGRAMS",
})
@GrantsGov.form(#{
  legacyFormId: 329,
  shortFormName: "Mandatory_SF424D",
  formVersion: "1.1",
  agencyCode: "SGG",
  ombNumber: "4040-0009",
  expirationDate: "2028-06-30",
})
model SF424DMandatory {
  /** The certifying official’s signature and title. */
  @UI.label("Authorized Representative")
  authorizedRepresentative: SF424DMandatoryRepresentative;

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
