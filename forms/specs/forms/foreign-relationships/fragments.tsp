import "simpler-forms";

import "#forms/index.tsp";
import "#questions/types/yes-no.tsp";

using SimplerForms;

namespace Forms.ForeignRelationships;

// =============================================================================
// DISCLOSURES
// =============================================================================

// The eight disclosure questions, in the DAT's order. Each question's wording is its
// section's label, in layout.tsp.
model Disclosures {
  talentRecruitment: TalentRecruitment;
  foreignFunding: ForeignFunding;
  foreignOwned: ForeignOwned;
  whollyForeignOwned: WhollyForeignOwned;
  ventureCapital: VentureCapital;
  salesTransfers: SalesTransfers;
  relatedForeignBusiness: RelatedForeignBusiness;
  foreignInstitution: ForeignInstitution;
}

// A Yes or No answer, and the details to give if the answer is Yes. Every question but 5
// asks this. Each question is its own model, so xsd.tsp can name its elements.
model Disclosure {
  answer: Questions.Types.YesNo;

  /** Required if you answered Yes. Enter up to 1,000 characters. */
  @UI.widget(Rendering.Widget.TextArea)
  @Validation.requiredWhenPath("answer", true)
  @UI.enabledWhen(Disclosure.answer, true)
  details?: Details;
}

model TalentRecruitment is Disclosure;
model ForeignFunding is Disclosure;
model ForeignOwned is Disclosure;
model WhollyForeignOwned is Disclosure;
model SalesTransfers is Disclosure;
model RelatedForeignBusiness is Disclosure;
model ForeignInstitution is Disclosure;

// Question 5 asks a follow-up, 5a, before the details.
model VentureCapital {
  answer: Questions.Types.YesNo;

  /** Required if you answered Yes to question 5. */
  @UI.widget(Rendering.Widget.Radio)
  @Validation.requiredWhen(VentureCapital.answer, true)
  @UI.enabledWhen(VentureCapital.answer, true)
  foreignAffiliation?: ForeignAffiliation;

  /** Required if you answered Yes or Unable to determine to question 5a. Enter up to 1,000 characters. */
  @UI.widget(Rendering.Widget.TextArea)
  @Validation.requiredWhen(
    VentureCapital.foreignAffiliation,
    ForeignAffiliation.yes
  )
  @Validation.requiredWhen(
    VentureCapital.foreignAffiliation,
    ForeignAffiliation.unableToDetermine
  )
  @UI.enabledWhenAny(
    VentureCapital.foreignAffiliation,
    ForeignAffiliation.yes,
    ForeignAffiliation.unableToDetermine
  )
  details?: Details;
}

// =============================================================================
// ANSWER TYPES
// =============================================================================

// `ForeignDisclosure:AN1to1000`
@minLength(1)
@maxLength(1000)
scalar Details extends string;

// `ForeignDisclosure:ForeignAffiliationDataType`. The form stores the choice as shown; xsd.tsp
// writes the XSD's codes.
/** Select Yes, No, or Unable to determine. */
enum ForeignAffiliation {
  yes: "Yes",
  no: "No",
  unableToDetermine: "Unable to determine",
}
