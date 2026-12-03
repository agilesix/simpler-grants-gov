import "#forms/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/types/yes-no.tsp";
import "simpler-forms";
import "simpler-forms-sgg";
import "@typespec/json-schema";
using SimplerForms;
namespace Forms.DisclosureOfForeignRelationships;

enum ForeignAffiliationAnswer {
  yes: "Y: Yes",
  no: "N: No",
  unable: "Unable to determine",
}
@TypeSpec.JsonSchema.jsonSchema
@Meta.form(#{
  id: "disclosure-of-foreign-relationships",
  formName: "Disclosure of Foreign Relationships",
})
@GrantsGov.form(#{
  legacyFormId: 820,
  shortFormName: "ForeignDisclosure",
  formVersion: "1.0",
  agencyCode: "GOV",
})
@UI.label("Disclosure of Foreign Relationships")
@TypeSpec.JsonSchema.extension("additionalProperties", false)
// Require details only when the investment applies and its affiliation is Yes or uncertain.
@TypeSpec.JsonSchema.extension(
  "allOf",
  #[
    #{
      `if`: #{
        properties: #{
          venture_capital: #{ `const`: true },
          foreign_affiliation: #{ `enum`: #["Y: Yes", "Unable to determine"] },
        },
        required: #["venture_capital", "foreign_affiliation"],
      },
      then: #{ required: #["foreign_affiliation_details"] },
    }
  ]
)
@Validation.requiredPathWhen(
  "foreign_talent_recruitment_details",
  "foreign_talent_recruitment",
  true
)
@Validation.requiredPathWhen("foreign_funding_details", "foreign_funding", true)
@Validation.requiredPathWhen("foreign_owned_details", "foreign_owned", true)
@Validation.requiredPathWhen(
  "wholly_foreign_owned_details",
  "wholly_foreign_owned",
  true
)
@Validation.requiredPathWhen("foreign_affiliation", "venture_capital", true)
@Validation.requiredPathWhen("sales_transfers_details", "sales_transfers", true)
@Validation.requiredPathWhen(
  "related_foreign_business_details",
  "related_foreign_business",
  true
)
@Validation.requiredPathWhen(
  "foreign_institution_details",
  "foreign_institution",
  true
)
model ForeignRelationshipsForm {
  /** Pre-populated from the SF424 (R & R). This field is required. */
  @Meta.role(ResponseRole.systemValue)
  @UI.readOnly
  @UI.label("Applicant or awardee name")
  applicant_name: Questions.Organizations.OrgName;

  /** The application cover supplies the EIN, or the UEI if an EIN is unavailable. */
  @Meta.role(ResponseRole.systemValue)
  @UI.readOnly
  @UI.label("Applicant or awardee EIN or UEI")
  ein: Questions.Organizations.OrgEin;

  /** Is any owner or covered individual of the applicant or awardee party to any malign foreign talent recruitment program? */
  @UI.label("Foreign Talent Recruitment")
  foreign_talent_recruitment: Questions.Types.YesNo;

  /** If yes, disclose the first and last name of each owner or covered individual, identify their role (i.e., owner or covered individual), and the malign foreign talent recruitment program. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Foreign Talent Recruitment Details")
  @UI.enabledWhen(ForeignRelationshipsForm.foreign_talent_recruitment, true)
  foreign_talent_recruitment_details?: string;

  /** Is there a parent company, joint venture, or subsidiary, of the applicant or awardee that is based in or receives funding from, any foreign country of concern? */
  @UI.label("Foreign Funding")
  foreign_funding: Questions.Types.YesNo;

  /** If yes, disclose the name, full address, applicant or awardee relationships (i.e., parent company, joint venture, or subsidiary) of each entity based in, or funded by, any foreign country of concern. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Foreign Funding Details")
  @UI.enabledWhen(ForeignRelationshipsForm.foreign_funding, true)
  foreign_funding_details?: string;

  /** Does the applicant or awardee have any current or pending contractual or financial obligation or other agreement specific to a business arrangement, or joint venture-like arrangement with an enterprise owned by a foreign state or any foreign entity? */
  @UI.label("Foreign Owned")
  foreign_owned: Questions.Types.YesNo;

  /** If yes, disclose the name of each enterprise or foreign entity, type of obligation, agreement, or arrangement (i.e., contractual, financial, or other), description of obligation, agreement, or arrangement, and the foreign state(s) and/or the country of the foreign entity (or entities). */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Foreign Owned Details")
  @UI.enabledWhen(ForeignRelationshipsForm.foreign_owned, true)
  foreign_owned_details?: string;

  /** Is the applicant or awardee wholly owned in a foreign country? */
  @UI.label("Wholly Foreign Owned")
  wholly_foreign_owned: Questions.Types.YesNo;

  /** If yes, disclose the foreign country. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Wholly Foreign Owned Details")
  @UI.enabledWhen(ForeignRelationshipsForm.wholly_foreign_owned, true)
  wholly_foreign_owned_details?: string;

  /** Does the applicant or awardee have any venture capital or institutional investment? */
  @UI.label("Venture Capital")
  venture_capital: Questions.Types.YesNo;

  /** Does the investing entity have a general partner or any other individual holding a leadership role who has a foreign affiliation with any foreign country of concern? */
  @UI.label("Foreign Affiliation")
  @UI.enabledWhen(ForeignRelationshipsForm.venture_capital, true)
  @UI.widget(Rendering.Widget.Select)
  foreign_affiliation?: ForeignAffiliationAnswer;

  /** If yes or unable to determine, disclose the venture capital or institutional investing entity’s name, the percentage of ownership obtained by the investing entity, and the type of investment (i.e., equity, debt, or combination of equity and debt). */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Foreign Affiliation Details")
  @UI.enabledWhenAny(
    ForeignRelationshipsForm.foreign_affiliation,
    "Y: Yes",
    "Unable to determine"
  )
  foreign_affiliation_details?: string;

  /** During the previous 5-year period, did the applicant or awardee have any technology licensing or intellectual property sales or transfers, to a foreign country of concern? */
  @UI.label("Sales Transfers")
  sales_transfers: Questions.Types.YesNo;

  /** If yes, disclose the name, address, and country, of the institution or entity that licensed, purchased, or received the technology or intellectual property. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Sales Transfers Details")
  @UI.enabledWhen(ForeignRelationshipsForm.sales_transfers, true)
  sales_transfers_details?: string;

  /** Is there any foreign business entity, offshore entity, or entity outside the United States related to the applicant or awardee? */
  @UI.label("Related Foreign Business")
  related_foreign_business: Questions.Types.YesNo;

  /** If yes, disclose the entity name, relationship type (i.e., foreign business entity, offshore entity, entity outside the United States), description of the relationship to the applicant or awardee, and entity address and country. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Related Foreign Business Details")
  @UI.enabledWhen(ForeignRelationshipsForm.related_foreign_business, true)
  related_foreign_business_details?: string;

  /** Does the applicant or awardee have an owner, officer, or covered individual that has a foreign affiliation with a research institution located in a foreign country of concern? */
  @UI.label("Foreign Institution")
  foreign_institution: Questions.Types.YesNo;

  /** If yes, disclose the first and last name of each owner, officer, or covered individual that has a foreign affiliation with a foreign country of concern, identify their role (i.e., owner, officer, or covered individual), and the name of the foreign research institution and the foreign country of concern where it is located. */
  @minLength(1)
  @maxLength(1000)
  @UI.label("Foreign Institution Details")
  @UI.enabledWhen(ForeignRelationshipsForm.foreign_institution, true)
  foreign_institution_details?: string;
}
