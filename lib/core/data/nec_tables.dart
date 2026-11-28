class NecConductorSpec {
  final String awg;
  final int cmil;
  final int cu60;
  final int cu75;
  final int cu90;
  final int al60;
  final int al75;
  final int al90;
  final String emt3Cond;
  final String emt4Cond;

  const NecConductorSpec({
    required this.awg,
    required this.cmil,
    required this.cu60,
    required this.cu75,
    required this.cu90,
    required this.al60,
    required this.al75,
    required this.al90,
    required this.emt3Cond,
    required this.emt4Cond,
  });

  int ampacity({required bool isCopper, required int tempC}) {
    if (isCopper) {
      return switch (tempC) {
        60 => cu60,
        90 => cu90,
        _ => cu75,
      };
    }
    return switch (tempC) {
      60 => al60,
      90 => al90,
      _ => al75,
    };
  }
}

class NecArticleRef {
  final String article;
  final String title;
  final String summary;
  final int releaseStage;

  const NecArticleRef({
    required this.article,
    required this.title,
    required this.summary,
    required this.releaseStage,
  });
}

class NecGecEntry {
  final String maxServiceCuAwg;
  final String gecCopperAwg;
  final String gecAluminumAwg;

  const NecGecEntry({
    required this.maxServiceCuAwg,
    required this.gecCopperAwg,
    required this.gecAluminumAwg,
  });
}

class NecEgcEntry {
  final int maxOcpdAmps;
  final String egcCopperAwg;
  final String egcAluminumAwg;

  const NecEgcEntry({
    required this.maxOcpdAmps,
    required this.egcCopperAwg,
    required this.egcAluminumAwg,
  });
}

class NecTables {
  const NecTables._();

  /// Standard OCPD ampere ratings per NEC 240.6(A).
  static const List<int> standardOcpdRatings = [
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    60,
    70,
    80,
    90,
    100,
    110,
    125,
    150,
    175,
    200,
    225,
    250,
    300,
    350,
    400,
    450,
    500,
    600,
    700,
    800,
    1000,
    1200,
  ];

  /// NEC Table 310.16 ampacities (THHN/THWN-2) and Annex C EMT trade sizes.
  static const List<NecConductorSpec> conductors = [
    NecConductorSpec(
      awg: '14 AWG',
      cmil: 4110,
      cu60: 15,
      cu75: 20,
      cu90: 25,
      al60: 0,
      al75: 0,
      al90: 0,
      emt3Cond: '1/2"',
      emt4Cond: '1/2"',
    ),
    NecConductorSpec(
      awg: '12 AWG',
      cmil: 6530,
      cu60: 20,
      cu75: 25,
      cu90: 30,
      al60: 15,
      al75: 20,
      al90: 25,
      emt3Cond: '1/2"',
      emt4Cond: '1/2"',
    ),
    NecConductorSpec(
      awg: '10 AWG',
      cmil: 10380,
      cu60: 30,
      cu75: 35,
      cu90: 40,
      al60: 25,
      al75: 30,
      al90: 35,
      emt3Cond: '1/2"',
      emt4Cond: '1/2"',
    ),
    NecConductorSpec(
      awg: '8 AWG',
      cmil: 16510,
      cu60: 40,
      cu75: 50,
      cu90: 55,
      al60: 35,
      al75: 40,
      al90: 45,
      emt3Cond: '1/2"',
      emt4Cond: '3/4"',
    ),
    NecConductorSpec(
      awg: '6 AWG',
      cmil: 26240,
      cu60: 55,
      cu75: 65,
      cu90: 75,
      al60: 40,
      al75: 50,
      al90: 55,
      emt3Cond: '3/4"',
      emt4Cond: '3/4"',
    ),
    NecConductorSpec(
      awg: '4 AWG',
      cmil: 41740,
      cu60: 70,
      cu75: 85,
      cu90: 95,
      al60: 55,
      al75: 65,
      al90: 75,
      emt3Cond: '1"',
      emt4Cond: '1"',
    ),
    NecConductorSpec(
      awg: '3 AWG',
      cmil: 52620,
      cu60: 85,
      cu75: 100,
      cu90: 115,
      al60: 65,
      al75: 75,
      al90: 85,
      emt3Cond: '1"',
      emt4Cond: '1-1/4"',
    ),
    NecConductorSpec(
      awg: '2 AWG',
      cmil: 66360,
      cu60: 95,
      cu75: 115,
      cu90: 130,
      al60: 75,
      al75: 90,
      al90: 100,
      emt3Cond: '1-1/4"',
      emt4Cond: '1-1/4"',
    ),
    NecConductorSpec(
      awg: '1 AWG',
      cmil: 83690,
      cu60: 110,
      cu75: 130,
      cu90: 145,
      al60: 85,
      al75: 100,
      al90: 115,
      emt3Cond: '1-1/4"',
      emt4Cond: '1-1/2"',
    ),
    NecConductorSpec(
      awg: '1/0 AWG',
      cmil: 105600,
      cu60: 125,
      cu75: 150,
      cu90: 170,
      al60: 100,
      al75: 120,
      al90: 135,
      emt3Cond: '1-1/2"',
      emt4Cond: '1-1/2"',
    ),
    NecConductorSpec(
      awg: '2/0 AWG',
      cmil: 133100,
      cu60: 145,
      cu75: 175,
      cu90: 195,
      al60: 115,
      al75: 135,
      al90: 150,
      emt3Cond: '1-1/2"',
      emt4Cond: '2"',
    ),
    NecConductorSpec(
      awg: '3/0 AWG',
      cmil: 167800,
      cu60: 165,
      cu75: 200,
      cu90: 225,
      al60: 130,
      al75: 155,
      al90: 175,
      emt3Cond: '2"',
      emt4Cond: '2"',
    ),
    NecConductorSpec(
      awg: '4/0 AWG',
      cmil: 211600,
      cu60: 195,
      cu75: 230,
      cu90: 260,
      al60: 150,
      al75: 180,
      al90: 205,
      emt3Cond: '2"',
      emt4Cond: '2-1/2"',
    ),
    NecConductorSpec(
      awg: '250 kcmil',
      cmil: 250000,
      cu60: 215,
      cu75: 255,
      cu90: 290,
      al60: 170,
      al75: 205,
      al90: 230,
      emt3Cond: '2-1/2"',
      emt4Cond: '2-1/2"',
    ),
    NecConductorSpec(
      awg: '300 kcmil',
      cmil: 300000,
      cu60: 240,
      cu75: 285,
      cu90: 320,
      al60: 195,
      al75: 230,
      al90: 260,
      emt3Cond: '2-1/2"',
      emt4Cond: '3"',
    ),
    NecConductorSpec(
      awg: '350 kcmil',
      cmil: 350000,
      cu60: 260,
      cu75: 310,
      cu90: 350,
      al60: 210,
      al75: 250,
      al90: 280,
      emt3Cond: '2-1/2"',
      emt4Cond: '3"',
    ),
    NecConductorSpec(
      awg: '400 kcmil',
      cmil: 400000,
      cu60: 280,
      cu75: 335,
      cu90: 380,
      al60: 225,
      al75: 270,
      al90: 305,
      emt3Cond: '3"',
      emt4Cond: '3"',
    ),
    NecConductorSpec(
      awg: '500 kcmil',
      cmil: 500000,
      cu60: 320,
      cu75: 380,
      cu90: 430,
      al60: 260,
      al75: 310,
      al90: 350,
      emt3Cond: '3"',
      emt4Cond: '3-1/2"',
    ),
  ];

  /// NEC Table 250.66 Grounding Electrode Conductor (GEC) sizing.
  static const List<NecGecEntry> gecTable = [
    NecGecEntry(
      maxServiceCuAwg: '2 AWG or smaller',
      gecCopperAwg: '8 AWG',
      gecAluminumAwg: '6 AWG',
    ),
    NecGecEntry(
      maxServiceCuAwg: '1 AWG or 1/0 AWG',
      gecCopperAwg: '6 AWG',
      gecAluminumAwg: '4 AWG',
    ),
    NecGecEntry(
      maxServiceCuAwg: '2/0 AWG or 3/0 AWG',
      gecCopperAwg: '4 AWG',
      gecAluminumAwg: '2 AWG',
    ),
    NecGecEntry(
      maxServiceCuAwg: 'Over 3/0 AWG through 350 kcmil',
      gecCopperAwg: '2 AWG',
      gecAluminumAwg: '1/0 AWG',
    ),
    NecGecEntry(
      maxServiceCuAwg: 'Over 350 kcmil through 600 kcmil',
      gecCopperAwg: '1/0 AWG',
      gecAluminumAwg: '3/0 AWG',
    ),
    NecGecEntry(
      maxServiceCuAwg: 'Over 600 kcmil through 1100 kcmil',
      gecCopperAwg: '2/0 AWG',
      gecAluminumAwg: '4/0 AWG',
    ),
  ];

  /// NEC Table 250.122 Minimum Equipment Grounding Conductor (EGC) sizing.
  static const List<NecEgcEntry> egcTable = [
    NecEgcEntry(maxOcpdAmps: 15, egcCopperAwg: '14 AWG', egcAluminumAwg: '12 AWG'),
    NecEgcEntry(maxOcpdAmps: 20, egcCopperAwg: '12 AWG', egcAluminumAwg: '10 AWG'),
    NecEgcEntry(maxOcpdAmps: 60, egcCopperAwg: '10 AWG', egcAluminumAwg: '8 AWG'),
    NecEgcEntry(maxOcpdAmps: 100, egcCopperAwg: '8 AWG', egcAluminumAwg: '6 AWG'),
    NecEgcEntry(maxOcpdAmps: 200, egcCopperAwg: '6 AWG', egcAluminumAwg: '4 AWG'),
    NecEgcEntry(maxOcpdAmps: 300, egcCopperAwg: '4 AWG', egcAluminumAwg: '2 AWG'),
    NecEgcEntry(maxOcpdAmps: 400, egcCopperAwg: '3 AWG', egcAluminumAwg: '1 AWG'),
    NecEgcEntry(maxOcpdAmps: 500, egcCopperAwg: '2 AWG', egcAluminumAwg: '1/0 AWG'),
    NecEgcEntry(maxOcpdAmps: 600, egcCopperAwg: '1 AWG', egcAluminumAwg: '2/0 AWG'),
    NecEgcEntry(maxOcpdAmps: 800, egcCopperAwg: '1/0 AWG', egcAluminumAwg: '3/0 AWG'),
    NecEgcEntry(maxOcpdAmps: 1000, egcCopperAwg: '2/0 AWG', egcAluminumAwg: '4/0 AWG'),
    NecEgcEntry(maxOcpdAmps: 1200, egcCopperAwg: '3/0 AWG', egcAluminumAwg: '250 kcmil'),
  ];

  /// Searchable NEC 2023 quick-reference articles across Releases 1–5.
  static const List<NecArticleRef> articles = [
    NecArticleRef(
      article: 'NEC 110.9',
      title: 'Interrupting Rating',
      summary:
          'Equipment intended to interrupt current at fault levels shall have an interrupting rating not less than the nominal circuit voltage and the current available at the line terminals.',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 110.14(C)',
      title: 'Temperature Limitations',
      summary:
          'Terminations 100A or less (or 14–1 AWG) default to the 60°C column unless listed 75°C; circuits over 100A (or >1 AWG) use the 75°C column.',
      releaseStage: 2,
    ),
    NecArticleRef(
      article: 'NEC 210.8',
      title: 'GFCI Protection for Personnel',
      summary:
          'Class A GFCI protection (4–6 mA trip) required in bathrooms, kitchens, garages, outdoors, basements, and commercial wet/kitchen locations.',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 210.19',
      title: 'Branch-Circuit Conductors',
      summary:
          'Branch-circuit conductors shall have an ampacity not less than the noncontinuous load plus 125% of the continuous load.',
      releaseStage: 1,
    ),
    NecArticleRef(
      article: 'NEC 215.2',
      title: 'Feeder Minimum Rating and Size',
      summary:
          'Feeder conductors must carry 125% of continuous loads plus 100% of noncontinuous loads. Info Note 2 recommends <=3% feeder voltage drop and <=5% total.',
      releaseStage: 2,
    ),
    NecArticleRef(
      article: 'NEC 220.12',
      title: 'Lighting Load for Specified Occupancies',
      summary:
          'Dwelling unit general lighting is calculated at 3 VA per sq ft of floor area (excluding open porches and garages).',
      releaseStage: 1,
    ),
    NecArticleRef(
      article: 'NEC 220.42',
      title: 'General Lighting Demand Factors',
      summary:
          'Dwelling units: first 3,000 VA at 100%, 3,001 to 120,000 VA at 35%, and remainder over 120,000 VA at 25%.',
      releaseStage: 1,
    ),
    NecArticleRef(
      article: 'NEC 220.52',
      title: 'Small Appliance & Laundry Loads',
      summary:
          'Include 1,500 VA for each 20A small-appliance branch circuit (minimum 2) and 1,500 VA for each laundry branch circuit before applying Table 220.42.',
      releaseStage: 1,
    ),
    NecArticleRef(
      article: 'NEC 230.42',
      title: 'Service Conductor Minimum Size',
      summary:
          'Service-entrance conductors must have ampacity >= sum of noncontinuous loads + 125% of continuous loads after demand factors.',
      releaseStage: 1,
    ),
    NecArticleRef(
      article: 'NEC 240.4',
      title: 'Protection of Conductors',
      summary:
          'Conductors must be protected against overcurrent in accordance with their ampacities, with small-conductor limits in 240.4(D) (14 AWG=15A, 12 AWG=20A, 10 AWG=30A).',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 240.6(A)',
      title: 'Standard Ampere Ratings',
      summary:
          'Standard OCPD ratings: 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 110, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500, 600, 800, 1000, 1200 A.',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 240.21(B)',
      title: 'Feeder Taps (10-Ft & 25-Ft Rules)',
      summary:
          '10-ft tap ampacity >= tap load and >= 10% of feeder OCPD; 25-ft tap ampacity >= 1/3 of feeder OCPD and must terminate in a single OCPD.',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 242',
      title: 'Overvoltage Protection (SPD)',
      summary:
          'Type 1 SPDs connect on the line side of the service disconnect; Type 2 SPDs connect on the load side and are required on dwelling services (230.67).',
      releaseStage: 3,
    ),
    NecArticleRef(
      article: 'NEC 250.52',
      title: 'Grounding Electrodes',
      summary:
          'Permitted electrodes include metal underground water pipe, metal frame of building, concrete-encased (Ufer, 20 ft of 1/2" rebar or 4 AWG Cu), ground ring, and rod/pipe electrodes.',
      releaseStage: 4,
    ),
    NecArticleRef(
      article: 'NEC 250.53',
      title: 'Grounding Electrode System Installation',
      summary:
          'A single rod, pipe, or plate electrode with resistance > 25 ohms to ground must be augmented by one additional electrode spaced >= 6 ft apart.',
      releaseStage: 4,
    ),
    NecArticleRef(
      article: 'NEC 250.66',
      title: 'Size of Grounding Electrode Conductor',
      summary:
          'GEC sized from the largest ungrounded service-entrance conductor (e.g., 2/0–3/0 Cu -> 4 AWG Cu GEC; rod-only sole connection max 6 AWG Cu).',
      releaseStage: 4,
    ),
    NecArticleRef(
      article: 'NEC 250.122',
      title: 'Size of Equipment Grounding Conductors',
      summary:
          'EGC sized by the rating of the OCPD ahead of the circuit (e.g., 100A -> 8 AWG Cu, 200A -> 6 AWG Cu, 400A -> 3 AWG Cu).',
      releaseStage: 4,
    ),
    NecArticleRef(
      article: 'NEC 310.16',
      title: 'Conductor Ampacities (<= 2000V)',
      summary:
          'Allowable ampacities of not more than three current-carrying insulated conductors in a raceway, cable, or earth at 30°C ambient.',
      releaseStage: 2,
    ),
  ];
}
