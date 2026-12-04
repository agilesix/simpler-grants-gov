import "simpler-forms";
import "./form.tsp";
using SimplerForms;
namespace Forms.DisclosureOfForeignRelationships;

@UI.layout(ForeignRelationshipsForm)
model ForeignRelationshipsLayout {
  /**
   * Covered individual - the term "covered individual" means an individual who- (A) contributes in a substantive, meaningful way to the scientific development or execution of a research and development project proposed to be carried out with a research and development award from a federal research agency; and (B) is designated as a covered individual by the federal research agency concerned.
   *
   * Foreign affiliation - the term "foreign affiliation" means a funded or unfunded academic, professional, or institutional appointment or position with a foreign government or government-owned entity, whether full-time, part-time, or voluntary. This includes appointments or positions deemed adjunct, visiting, or honorary with research institutions located in a foreign country of concern.
   *
   * Foreign country of concern - the term "foreign country of concern" means the People's Republic of China, the Democratic People's Republic of Korea, the Russian Federation, the Islamic Republic of Iran, or any other country determined to be a country of concern by the Secretary of State.
   *
   * Malign foreign talent recruitment program - the term "malign foreign talent recruitment program" has the meaning given such term in section 19237 of title 42.
   *
   * Federally funded award - the term "federally funded award" means a Phase I, Phase II (including a Phase II award under subsection (cc)), or Phase III SBIR or STTR award made using a funding agreement.
   */
  @UI.label("Relevant Definitions")
  definitions: {};

  @UI.label("Applicant")
  applicant: {
    applicant_name: ForeignRelationshipsForm.applicant_name;
    ein: ForeignRelationshipsForm.ein;
  };

  /**
   * Responses to disclosure questions may contain trade secrets or commercial or financial information that is privileged or confidential and is exempt from public disclosure. Such information shall be used or disclosed only for evaluation purposes or in accordance with an award between the submitter and the Government.
   *
   * See the Required Disclosures of Foreign Affiliations or Relationships page on SBIR.gov for the Secretary of State’s current list of countries of concern.
   */
  @UI.label("About these disclosures")
  confidentiality: {};

  @UI.label("Foreign relationships")
  relationships: {
    foreign_talent_recruitment: ForeignRelationshipsForm.foreign_talent_recruitment;
    foreign_talent_recruitment_details: ForeignRelationshipsForm.foreign_talent_recruitment_details;
    foreign_funding: ForeignRelationshipsForm.foreign_funding;
    foreign_funding_details: ForeignRelationshipsForm.foreign_funding_details;
    foreign_owned: ForeignRelationshipsForm.foreign_owned;
    foreign_owned_details: ForeignRelationshipsForm.foreign_owned_details;
    wholly_foreign_owned: ForeignRelationshipsForm.wholly_foreign_owned;
    wholly_foreign_owned_details: ForeignRelationshipsForm.wholly_foreign_owned_details;
    venture_capital: ForeignRelationshipsForm.venture_capital;
  };

  @UI.label("Venture capital affiliations")
  @UI.visibleWhen(ForeignRelationshipsForm.venture_capital, true)
  affiliation: {
    foreign_affiliation: ForeignRelationshipsForm.foreign_affiliation;
    foreign_affiliation_details: ForeignRelationshipsForm.foreign_affiliation_details;
  };

  @UI.label("Other foreign relationships")
  other: {
    sales_transfers: ForeignRelationshipsForm.sales_transfers;
    sales_transfers_details: ForeignRelationshipsForm.sales_transfers_details;
    related_foreign_business: ForeignRelationshipsForm.related_foreign_business;
    related_foreign_business_details: ForeignRelationshipsForm.related_foreign_business_details;
    foreign_institution: ForeignRelationshipsForm.foreign_institution;
    foreign_institution_details: ForeignRelationshipsForm.foreign_institution_details;
  };

  /**
   * The disclosure of foreign relationships is required by small businesses as a part of USDA’s due diligence program that is established and implemented under Section 9 of the Small Business Act (15 U.S.C. 638(vv)). Sections 4(b)(2)(B) and 5(c) of the Small Business Innovation Research and Small Business Technology Transfer Extension Act of 2022 (Public Law 117-183, September 30, 2022) exclude the application of the Paperwork Reduction Act of 1995 (44 U.S.C. 3501 et seq.) to the collection of information related to the implementation of a due diligence program authorized by 15 U.S.C. 638(vv). Therefore, the completion of this form is exempt from the requirements of the Paperwork Reduction Act.
   */
  @UI.label("Collecting this information")
  collection: {};
}
