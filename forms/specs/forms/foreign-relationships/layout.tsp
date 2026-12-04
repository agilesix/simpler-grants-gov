import "simpler-forms";

import "./form.tsp";

using SimplerForms;

namespace Forms.ForeignRelationships;

// =============================================================================
// FORM LAYOUT
// =============================================================================

// The definitions, the applicant, then the eight questions. Each question's wording labels
// its answer, and its "If yes" instruction labels its details. Section descriptions quote
// the form's text exactly, as markdown.
@UI.layout(ForeignRelationships)
model ForeignRelationshipsLayout {
  /**
   * **Covered individual** - the term "covered individual" means an individual who- (A) contributes in a substantive, meaningful way to the scientific development or execution of a research and development project proposed to be carried out with a research and development award from a federal research agency; and (B) is designated as a covered individual by the federal research agency concerned.
   *
   * **Foreign affiliation** - the term "foreign affiliation" means a funded or unfunded academic, professional, or institutional appointment or position with a foreign government or government-owned entity, whether full-time, part-time, or voluntary. This includes appointments or positions deemed adjunct, visiting, or honorary with research institutions located in a foreign country of concern.
   *
   * **Foreign country of concern** - the term "foreign country of concern" means the People's Republic of China, the Democratic People's Republic of Korea, the Russian Federation, the Islamic Republic of Iran, or any other country determined to be a country of concern by the Secretary of State.
   *
   * **Malign foreign talent recruitment program** - the term "malign foreign talent recruitment program" has the meaning given such term in section 19237 of title 42.
   *
   * **Federally funded award** - the term "federally funded award" means a Phase I, Phase II (including a Phase II award under subsection (cc)), or Phase III SBIR or STTR award made using a funding agreement.
   */
  @UI.label("Relevant Definitions")
  definitions: {};

  @UI.label("Applicant or Awardee")
  applicant: {
    organizationName: ForeignRelationships.organizationName;
    ein: ForeignRelationships.ein;
  };

  /**
   * Responses to disclosure questions may contain trade secrets or commercial or financial information that is privileged or confidential and is exempt from public disclosure. Such information shall be used or disclosed only for evaluation purposes or in accordance with an award between the submitter and the Government.
   *
   * An up-to-date list of countries determined to be countries of concern by the Secretary of State will be maintained and accessible on SBIR.gov at <https://www.sbir.gov/foreign_disclosures>.
   */
  @UI.label("Disclosure Questions")
  @UI.field(ForeignRelationships.disclosures)
  disclosures: {
    @UI.flatten
    @UI.field(Disclosures.talentRecruitment)
    talentRecruitment: {
      @UI.label("1. Is any owner or covered individual of the applicant or awardee party to any malign foreign talent recruitment program?")
      answer: TalentRecruitment.answer;

      @UI.label("If yes, disclose the first and last name of each owner or covered individual, identify their role (i.e., owner or covered individual), and the malign foreign talent recruitment program.")
      details: TalentRecruitment.details;
    };

    @UI.flatten
    @UI.field(Disclosures.foreignFunding)
    foreignFunding: {
      @UI.label("2. Is there a parent company, joint venture, or subsidiary, of the applicant or awardee that is based in or receives funding from, any foreign country of concern?")
      answer: ForeignFunding.answer;

      @UI.label("If yes, disclose the name, full address, applicant or awardee relationships (i.e., parent company, joint venture, or subsidiary) of each entity based in, or funded by, any foreign country of concern.")
      details: ForeignFunding.details;
    };

    @UI.flatten
    @UI.field(Disclosures.foreignOwned)
    foreignOwned: {
      @UI.label("3. Does the applicant or awardee have any current or pending contractual or financial obligation or other agreement specific to a business arrangement, or joint venture-like arrangement with an enterprise owned by a foreign state or any foreign entity?")
      answer: ForeignOwned.answer;

      @UI.label("If yes, disclose the name of each enterprise or foreign entity, type of obligation, agreement, or arrangement (i.e., contractual, financial, or other), description of obligation, agreement, or arrangement, and the foreign state(s) and/or the country of the foreign entity (or entities).")
      details: ForeignOwned.details;
    };

    @UI.flatten
    @UI.field(Disclosures.whollyForeignOwned)
    whollyForeignOwned: {
      @UI.label("4. Is the applicant or awardee wholly owned in a foreign country?")
      answer: WhollyForeignOwned.answer;

      @UI.label("If yes, disclose the foreign country.")
      details: WhollyForeignOwned.details;
    };

    @UI.flatten
    @UI.field(Disclosures.ventureCapital)
    ventureCapital: {
      @UI.label("5. Does the applicant or awardee have any venture capital or institutional investment?")
      answer: VentureCapital.answer;

      @UI.label("5a. Does the investing entity have a general partner or any other individual holding a leadership role who has a foreign affiliation with any foreign country of concern?")
      foreignAffiliation: VentureCapital.foreignAffiliation;

      @UI.label("If yes or unable to determine, disclose the venture capital or institutional investing entity’s name, the percentage of ownership obtained by the investing entity, and the type of investment (i.e., equity, debt, or combination of equity and debt).")
      details: VentureCapital.details;
    };

    @UI.flatten
    @UI.field(Disclosures.salesTransfers)
    salesTransfers: {
      @UI.label("6. During the previous 5-year period, did the applicant or awardee have any technology licensing or intellectual property sales or transfers, to a foreign country of concern?")
      answer: SalesTransfers.answer;

      @UI.label("If yes, disclose the name, address, and country, of the institution or entity that licensed, purchased, or received the technology or intellectual property.")
      details: SalesTransfers.details;
    };

    @UI.flatten
    @UI.field(Disclosures.relatedForeignBusiness)
    relatedForeignBusiness: {
      @UI.label("7. Is there any foreign business entity, offshore entity, or entity outside the United States related to the applicant or awardee?")
      answer: RelatedForeignBusiness.answer;

      @UI.label("If yes, disclose the entity name, relationship type (i.e., foreign business entity, offshore entity, entity outside the United States), description of the relationship to the applicant or awardee, and entity address and country.")
      details: RelatedForeignBusiness.details;
    };

    @UI.flatten
    @UI.field(Disclosures.foreignInstitution)
    foreignInstitution: {
      @UI.label("8. Does the applicant or awardee have an owner, officer, or covered individual that has a foreign affiliation with a research institution located in a foreign country of concern?")
      answer: ForeignInstitution.answer;

      @UI.label("If yes, disclose the first and last name of each owner, officer, or covered individual that has a foreign affiliation with a foreign country of concern, identify their role (i.e., owner, officer, or covered individual), and the name of the foreign research institution and the foreign country of concern where it is located.")
      details: ForeignInstitution.details;
    };
  };

  /**
   * The disclosure of foreign relationships is required by small businesses as a part of USDA’s due diligence program that is established and implemented under Section 9 of the Small Business Act (15 U.S.C. 638(vv)). Sections 4(b)(2)(B) and 5(c) of the Small Business Innovation Research and Small Business Technology Transfer Extension Act of 2022 (Public Law 117-183, September 30, 2022) exclude the application of the Paperwork Reduction Act of 1995 (44 U.S.C. 3501 et seq.) to the collection of information related to the implementation of a due diligence program authorized by 15 U.S.C. 638(vv). Therefore, the completion of this form is exempt from the requirements of the Paperwork Reduction Act.
   */
  @UI.label("Due Diligence Program")
  dueDiligence: {};
}
