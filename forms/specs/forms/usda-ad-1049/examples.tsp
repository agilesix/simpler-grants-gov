import "./form.tsp";

namespace Forms.AD1049.Examples;

/** Two places of performance, one outside the United States. */
const twoPlaces: AD1049 = #{
  placesOfPerformance: #[
    #{
      street1: "100 Campus Drive",
      city: "Ames",
      county: "Story",
      country: Questions.Types.CountryCode.USA,
      state: Questions.Types.StateCode.IA,
      zipCode: "50011",
    },
    #{
      street1: "25 Research Road",
      street2: "Suite 4",
      city: "Guelph",
      country: Questions.Types.CountryCode.CAN,
      province: "Ontario",
      zipCode: "N1G 2W1",
    }
  ],
  workplacesNotIdentified: true,
  organizationName: "Lakeside State University",
  projectName: "Soil Health Monitoring Network",
  signer: #{
    name: #{ prefix: "Dr.", firstName: "Renee", lastName: "Alvarez" },
    title: "Director, Sponsored Programs",
  },
};

/** No places of performance. */
const noPlaces: AD1049 = #{
  organizationName: "Prairie Grain Cooperative, Inc.",
  projectName: "NA26NIFA0001",
  signer: #{
    name: #{ firstName: "Jordan", middleName: "Lee", lastName: "Park" },
    title: "Chief Financial Officer",
  },
};
