import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/certification/signer.tsp";
import "#questions/organization/index.tsp";
import "#questions/types/address.tsp";
import "#questions/types/yes-no.tsp";

import "./examples.tsp";

using SimplerForms;

namespace Forms.AD1049;

// The data only: how an applicant is shown it is `AD1049Layout`, in layout.tsp.
/** USDA AD-1049, Grants.gov version 2.0. */
@Sgg.sync(#{
  instructions: "e4684fba-a022-4df3-8d79-200a41c269ec",
  xml: "mapping",
})
@Meta.form(#{ id: "usda-ad-1049", formName: "USDA AD-1049" })
@GrantsGov.form(#{
  legacyFormId: 695,
  shortFormName: "AD_1049_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "0505-0027",
  expirationDate: "2025-09-30",
})
@example(Examples.twoPlaces, #{ title: "Two places of performance" })
@example(Examples.noPlaces, #{ title: "No places of performance" })
model AD1049 {
  /** Enter up to 10 places of performance. */
  @UI.label("Place of Performance")
  @maxItems(10)
  placesOfPerformance?: Questions.Types.Address[];

  /** Check to select. */
  @UI.label("Check if there are workplaces on file that are not identified here.")
  @UI.widget(Rendering.Widget.Checkbox)
  workplacesNotIdentified?: Questions.Types.YesNo;

  // Grants.gov copies the name from the SF-424. The API has no rule for that yet (#13670),
  // so the applicant enters it.
  @UI.label("Organization Name")
  organizationName: Questions.Organizations.OrgName;

  // `globLib:ProjectNameDataType`
  /** Enter the PR/Award Number or Project Name. This field is required. */
  @UI.label("PR/Award Number or Project Name")
  @minLength(1)
  @maxLength(60)
  projectName: string;

  signer: Questions.Certifications.Signer;
}
