import "simpler-forms";
import "./form.tsp";
using SimplerForms;
namespace Forms.LobbyingDisclosure;
model LobbyingPersonLayout {
  name: LobbyingPerson.name;
  address: LobbyingPerson.address;
}
@UI.layout(LobbyingDisclosure)
model LobbyingDisclosureLayout {
  @UI.label("Federal Action and Report") action: {
    actionType: LobbyingDisclosure.actionType;
    actionStatus: LobbyingDisclosure.actionStatus;
    reportType: LobbyingDisclosure.reportType;
    materialChange: LobbyingDisclosure.materialChange;
  };
  @UI.field(LobbyingDisclosure.reporting) reporting: {
    classification: ReportingRelationship.classification;
    entity: ReportingRelationship.entity;
    tier: ReportingRelationship.tier;
    primeEntity: ReportingRelationship.primeEntity;
  };
  @UI.label("Federal Program and Award") award: {
    federalAgency: LobbyingDisclosure.federalAgency;
    federalProgram: LobbyingDisclosure.federalProgram;
    actionNumber: LobbyingDisclosure.actionNumber;
    awardAmount: LobbyingDisclosure.awardAmount;
  };
  @UI.field(LobbyingDisclosure.registrant) registrant: LobbyingPersonLayout;
  @UI.field(LobbyingDisclosure.individuals) individuals: LobbyingPersonLayout;

  /** 11. Information requested through this form is authorized by title 31 U.S.C. section 1352. This disclosure of lobbying activities is a material representation of fact upon which reliance was placed by the tier above when the transaction was made or entered into. This disclosure is required pursuant to 31 U.S.C. 1352. This information will be reported to the Congress semi-annually and will be available for public inspection. Any person who fails to file the required disclosure shall be subject to a civil penalty of not less than $10,000 and not more than $100,000 for each such failure.
   *
   * * Signature: */
  @UI.field(LobbyingDisclosure.certifyingOfficial) certifyingOfficial: {
    name: CertifyingOfficial.name;
    title: CertifyingOfficial.title;
    phone: CertifyingOfficial.phone;
  };

  /** Grants.gov supplies the signature and date upon submission. */
  @UI.field(LobbyingDisclosure.submission) submission: {
    @UI.readOnly signature: SFLLLSubmission.signature;
    @UI.readOnly date: SFLLLSubmission.date;
  };
}
