import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/organization/index.tsp";

import "./examples.tsp";
import "./fragments.tsp";

using SimplerForms;

namespace Forms.ForeignRelationships;

// The data only: how an applicant is shown it is `ForeignRelationshipsLayout`, in layout.tsp.
/** Disclosure of Foreign Relationships, Grants.gov version 1.0. */
@Sgg.sync(#{
  instructions: "5d309c5a-ba05-435f-b55a-6db1d9b1002d",
  xml: "mapping",
})
@Meta.form(#{
  id: "foreign-relationships",
  formName: "Disclosure of Foreign Relationships",
})
@GrantsGov.form(#{
  legacyFormId: 820,
  shortFormName: "ForeignDisclosure",
  formVersion: "1.0",
  agencyCode: "SGG",
  expirationDate: "2025-09-30",
})
@example(Examples.nothingToDisclose, #{ title: "Nothing to disclose" })
@example(Examples.everyDisclosure, #{ title: "Yes to every question" })
model ForeignRelationships {
  // Grants.gov copies the name from the SF-424 (R&R). The API has no rule for that yet
  // (#13670), so the applicant enters it.
  /** Enter the legal name of the organization. */
  @UI.label("Applicant or awardee Name")
  organizationName: Questions.Organizations.OrgName;

  /** Enter the Employer Identification Number (EIN), or the UEI if there is no EIN. */
  @UI.label("Applicant or awardee EIN (UEI if EIN is unavailable)")
  ein: Questions.Organizations.OrgEin;

  disclosures: Disclosures;
}
