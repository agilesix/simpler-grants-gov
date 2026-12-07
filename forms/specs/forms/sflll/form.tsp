import "form-library-xml";
import "simpler-forms";
import "simpler-forms-sgg";

import "#forms/index.tsp";
import "#questions/opportunity/index.tsp";
import "#questions/types/budget.tsp";

import "./examples.tsp";
import "./fragments.tsp";

using SimplerForms;

namespace Forms.SFLLL;

// The data only: how an applicant is shown it is `SFLLLLayout`, in layout.tsp.
/** Disclosure of Lobbying Activities (SF-LLL), Grants.gov version 2.0. */
@Sgg.sync(#{
  instructions: "ec6246c8-a19c-404c-93fc-2ee3187bda40",
  xml: "mapping",
})
@Meta.form(#{
  id: "sflll",
  formName: "Disclosure of Lobbying Activities (SF-LLL)",
})
@GrantsGov.form(#{
  legacyFormId: 670,
  shortFormName: "SFLLL_2_0",
  formVersion: "2.0",
  agencyCode: "SGG",
  ombNumber: "4040-0013",
  expirationDate: "2028-06-30",
})
@example(Examples.prime, #{ title: "A prime awardee's initial filing" })
@example(Examples.subawardee, #{ title: "A subawardee's material change" })
model SFLLL {
  federalAction: FederalAction;
  report: Report;
  reportingEntity: ReportingEntity;

  // `xs:string`, 1–40 characters.
  /** Enter the name of the Federal Department or Agency making the award or loan commitment. This field is required. */
  @UI.label("Federal Department/Agency")
  @minLength(1)
  @maxLength(40)
  federalAgency: string;

  // SGG fills both from the opportunity's assistance listing, as the hand-written form does.
  /** Pre-populated from the application cover sheet. */
  @UI.label("Federal Program Name/Description")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.prePopulate(Sgg.PrePopulationRule.assistanceListingTitle)
  federalProgramName?: Questions.Opportunities.AssistanceListingTitle;

  /** Pre-populated from the application cover sheet. */
  @UI.label("Assistance Listing Number, if applicable")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.prePopulate(Sgg.PrePopulationRule.assistanceListingNumber)
  assistanceListingNumber?: Questions.Opportunities.AssistanceListingNumber;

  // `glob:StringMin1Max110Type`
  /** Enter the most appropriate Federal identifying number available for the Federal action, identified in item 1 (e.g., Request for Proposal (RFP) number, invitation for Bid (IFB) number, grant announcement number, the contract, grant, or loan award number, the application/proposal control number assigned by the Federal agency). Include prefixes, e.g., "RFP-DE-90-001". */
  @UI.label("Federal Action Number, if known")
  @minLength(1)
  @maxLength(110)
  federalActionNumber?: string;

  /** For a covered Federal action where there has been an award or loan commitment by the Federal agency, enter the Federal amount of the award/loan commitment of the prime entity identified in item 4 or 5. */
  @UI.label("Award Amount, if known")
  awardAmount?: Questions.Types.BudgetAmount;

  lobbyingRegistrant: LobbyingRegistrant;

  /** Enter up to 10 individuals performing services. */
  @UI.label("Individual Performing Services (including address if different from No. 10a)")
  @minItems(1)
  @maxItems(10)
  individualsPerformingServices: Individual[];

  signer: SFLLLSigner;
}
