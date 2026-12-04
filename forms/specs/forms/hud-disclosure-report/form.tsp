import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/certification/index.tsp";
import "#questions/organization/index.tsp";

import "./examples.tsp";
import "./fragments.tsp";

using SimplerForms;

namespace Forms.HUDDisclosureReport;

// The data only: how an applicant is shown it is `HUDDisclosureReportLayout`, in layout.tsp.
/** HUD Applicant/Recipient Disclosure/Update Report (HUD-2880), Grants.gov version 4.0. */
@Sgg.sync(#{
  instructions: "e9975d78-7ec0-4fe1-a152-028f7cbd72b6",
  xml: "mapping",
})
@Meta.form(#{
  id: "hud-disclosure-report",
  formName: "HUD Applicant/Recipient Disclosure/Update Report",
})
@GrantsGov.form(#{
  legacyFormId: 806,
  shortFormName: "HUD_DisclosureUpdateReport_4_0",
  formVersion: "4.0",
  agencyCode: "SGG",
  ombNumber: "2501-0044",
  expirationDate: "2027-02-28",
})
@example(Examples.belowThreshold, #{ title: "Below the threshold" })
@example(Examples.fullDisclosure, #{ title: "Full disclosure" })
model HUDDisclosureReport {
  /** Select the box that indicates if it is the first (Initial) disclosure report submitted by applicant/recipient or an update to a previously submitted report. */
  @UI.label("Report Type")
  reportType: ReportType;

  applicant: Applicant;
  project: Project;
  thresholds: Thresholds;
  otherGovernmentAssistance?: OtherGovernmentAssistance;
  interestedParties?: InterestedParties;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Signature")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Date")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  dateSigned?: Questions.Certifications.DateSigned;
}
