import "simpler-forms";

import "./form.tsp";

using SimplerForms;

namespace Forms.SFLLL;

// =============================================================================
// FORM LAYOUT
// =============================================================================

// One section per numbered paper item, as the hand-written SGG form has. Each item's
// unnumbered companions, such as the assistance listing number under item 7, join its
// section. The first section to show part of a field lays the field out; later sections
// name the rest with `::type`, from the form root.
@UI.layout(SFLLL)
model SFLLLLayout {
  /**
   * Complete this form to disclose lobbying activities pursuant to 31 U.S.C.1352
   *
   * According to the Paperwork Reduction Act, as amended, no persons are required to respond to a collection of information unless it displays a valid OMB Control Number. The valid OMB control number for this information collection is OMB No. 4040-0013. Public reporting burden for this collection of information is estimated to average 10 minutes per response, including time for reviewing instructions, searching existing data sources, gathering and maintaining the data needed, and completing and reviewing the collection of information. Send comments regarding the burden estimate or any other aspect of this collection of information, including suggestions for reducing this burden, to the Office of Management and Budget, Paperwork Reduction Project (4040-0013), Washington, DC 20503.
   */
  @UI.label("1. Type of Federal Action")
  @UI.field(SFLLL.federalAction)
  federalAction: {
    type: FederalAction.type;
  };

  @UI.label("2. Status of Federal Action")
  federalActionStatus: {
    status: SFLLL.federalAction::type.status;
  };

  @UI.label("3. Report Type")
  @UI.field(SFLLL.report)
  report: {
    type: Report.type;

    @UI.flatten
    @UI.field(Report.materialChange)
    materialChange: {
      year: MaterialChange.year;
      quarter: MaterialChange.quarter;
      lastReportDate: MaterialChange.lastReportDate;
    };
  };

  @UI.label("4. Name and Address of Reporting Entity")
  @UI.field(SFLLL.reportingEntity)
  reportingEntity: {
    entityType: ReportingEntity.entityType;
    tier: ReportingEntity.tier;

    @UI.flatten
    @UI.field(ReportingEntity.awardee)
    awardee: AwardeeLayout;
  };

  @UI.label("5. If Reporting Entity in No. 4 is Subawardee, Enter Name and Address of Prime")
  @UI.field(SFLLL.reportingEntity::type.prime)
  prime: AwardeeLayout;

  @UI.label("6. Federal Department/Agency")
  federalAgency: {
    federalAgency: SFLLL.federalAgency;
  };

  @UI.label("7. Federal Program Name/Description")
  federalProgram: {
    federalProgramName: SFLLL.federalProgramName;
    assistanceListingNumber: SFLLL.assistanceListingNumber;
  };

  @UI.label("8. Federal Action Number")
  federalActionNumber: {
    federalActionNumber: SFLLL.federalActionNumber;
  };

  @UI.label("9. Award Amount")
  awardAmount: {
    awardAmount: SFLLL.awardAmount;
  };

  @UI.label("10a. Name and Address of Lobbying Registrant")
  @UI.field(SFLLL.lobbyingRegistrant)
  lobbyingRegistrant: {
    @UI.flatten name: LobbyingRegistrant.name;
    @UI.flatten address: LobbyingRegistrant.address;
  };

  @UI.label("10b. Individual Performing Services")
  individuals: {
    individualsPerformingServices: SFLLL.individualsPerformingServices;
  };

  /**
   * Information requested through this form is authorized by title 31 U.S.C. section 1352. This disclosure of lobbying activities is a material representation of fact upon which reliance was placed by the tier above when the transaction was made or entered into. This disclosure is required pursuant to 31 U.S.C. 1352. This information will be reported to the Congress semi-annually and will be available for public inspection. Any person who fails to file the required disclosure shall be subject to a civil penalty of not less than $10,000 and not more than $100,000 for each such failure.
   */
  @UI.label("11. Signature")
  @UI.field(SFLLL.signer)
  signer: {
    signature: SFLLLSigner.signature;
    @UI.flatten name: SFLLLSigner.name;
    title: SFLLLSigner.title;
    telephone: SFLLLSigner.telephone;
    dateSigned: SFLLLSigner.dateSigned;
  };
}

// The reporting entity or its prime: the name, the address, and the congressional district.
model AwardeeLayout {
  name: Awardee.name;
  @UI.flatten address: Awardee.address;
  congressionalDistrict: Awardee.congressionalDistrict;
}
