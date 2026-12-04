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

namespace Forms.AD1052;

// The data only: how an applicant is shown it is `AD1052Layout`, in layout.tsp.
/** USDA AD-1052, Grants.gov version 2.0. */
@Sgg.sync(#{
  instructions: "fa7fe137-059b-4cc2-82b9-74e07f17000d",
  xml: "mapping",
})
@Meta.form(#{ id: "usda-ad-1052", formName: "USDA AD-1052" })
@GrantsGov.form(#{
  legacyFormId: 696,
  shortFormName: "AD_1052_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "0505-0027",
  expirationDate: "2025-09-30",
})
@example(Examples.twoPlaces, #{ title: "Two places of performance" })
@example(Examples.noPlaces, #{ title: "No places of performance" })
model AD1052 {
  // `xs:gYear`, which has no year 0000 in XSD 1.0.
  /** Enter the Federal Fiscal Year. This field is required. */
  @UI.label("Federal Fiscal Year")
  @minLength(4)
  @maxLength(4)
  @pattern("^[1-9][0-9]{3}$")
  fiscalYear: string;

  /** One selection is required. */
  @UI.label("This certification is for a (check one)")
  @UI.widget(Rendering.Widget.Radio)
  certificationType: CertificationType;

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

// The XSD's two values, which the form stores as they are.
/** Select whether the certification is for the State or for a single State agency. */
enum CertificationType {
  allStateAgencies: "State (All State Agencies)",
  singleStateAgency: "Single State Agency",
}
