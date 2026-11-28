import 'dart:math' as math;
import '../../core/data/nec_tables.dart';

enum ConductorMaterial {
  copper('Cu', 12.9),
  aluminum('Al', 21.2);

  final String shortLabel;
  final double kFactor;
  const ConductorMaterial(this.shortLabel, this.kFactor);
}

enum InsulationTemp {
  c60(60, '60°C'),
  c75(75, '75°C'),
  c90(90, '90°C');

  final int degreesC;
  final String label;
  const InsulationTemp(this.degreesC, this.label);
}

class LoadCalcInput {
  final double floorAreaSqFt;
  final int smallAppCircuits;
  final int laundryCircuits;
  final double nonContinuousVa;
  final double continuousVa;
  final double voltage;
  final bool isThreePhase;
  final double oneWayLengthFt;
  final ConductorMaterial material;
  final InsulationTemp tempRating;
  final bool applyContinuousFactor;

  const LoadCalcInput({
    required this.floorAreaSqFt,
    required this.smallAppCircuits,
    required this.laundryCircuits,
    required this.nonContinuousVa,
    required this.continuousVa,
    required this.voltage,
    required this.isThreePhase,
    required this.oneWayLengthFt,
    required this.material,
    required this.tempRating,
    this.applyContinuousFactor = true,
  });
}

class LoadCalcResult {
  final double generalLightingVa;
  final double smallApplianceAndLaundryVa;
  final double lightingDemandVa;
  final double connectedLoadVa;
  final double totalDemandVa;
  final double totalDemandKva;
  final double requiredAmps;
  final int recommendedServiceAmps;
  final String conductorAwg;
  final int conductorAmpacity;
  final String conduitTradeSize;
  final double voltageDropVolts;
  final double voltageDropPercent;
  final bool isVoltageDropPass;

  const LoadCalcResult({
    required this.generalLightingVa,
    required this.smallApplianceAndLaundryVa,
    required this.lightingDemandVa,
    required this.connectedLoadVa,
    required this.totalDemandVa,
    required this.totalDemandKva,
    required this.requiredAmps,
    required this.recommendedServiceAmps,
    required this.conductorAwg,
    required this.conductorAmpacity,
    required this.conduitTradeSize,
    required this.voltageDropVolts,
    required this.voltageDropPercent,
    required this.isVoltageDropPass,
  });
}

class LoadCalcEngine {
  const LoadCalcEngine._();

  static LoadCalcResult calculate(LoadCalcInput input) {
    final safeSqFt = math.max(0.0, input.floorAreaSqFt);
    final safeSmallApp = math.max(0, input.smallAppCircuits);
    final safeLaundry = math.max(0, input.laundryCircuits);
    final safeNonCont = math.max(0.0, input.nonContinuousVa);
    final safeCont = math.max(0.0, input.continuousVa);
    final safeVoltage = input.voltage > 0 ? input.voltage : 240.0;
    final safeLength = math.max(0.0, input.oneWayLengthFt);

    // NEC 220.12 & 220.52: 3 VA/sq ft + 1,500 VA per small appliance & laundry circuit.
    final generalLightingVa = safeSqFt * 3.0;
    final smallAndLaundryVa = (safeSmallApp + safeLaundry) * 1500.0;
    final subtotalLightingVa = generalLightingVa + smallAndLaundryVa;

    // NEC Table 220.42 dwelling lighting demand factors.
    final double lightingDemandVa;
    if (subtotalLightingVa <= 3000.0) {
      lightingDemandVa = subtotalLightingVa;
    } else if (subtotalLightingVa <= 120000.0) {
      lightingDemandVa = 3000.0 + (subtotalLightingVa - 3000.0) * 0.35;
    } else {
      lightingDemandVa =
          3000.0 + (117000.0 * 0.35) + (subtotalLightingVa - 120000.0) * 0.25;
    }

    final connectedLoadVa = subtotalLightingVa + safeNonCont + safeCont;
    final continuousMultiplier = input.applyContinuousFactor ? 1.25 : 1.0;
    final totalDemandVa =
        lightingDemandVa + safeNonCont + (safeCont * continuousMultiplier);
    final totalDemandKva = totalDemandVa / 1000.0;

    final divisor =
        input.isThreePhase ? safeVoltage * math.sqrt(3) : safeVoltage;
    final requiredAmps = divisor > 0 ? totalDemandVa / divisor : 0.0;

    final conductor = selectConductor(
      requiredAmps: requiredAmps,
      material: input.material,
      tempRating: input.tempRating,
    );

    final conduitTradeSize = input.isThreePhase
        ? conductor.emt4Cond
        : conductor.emt3Cond;

    final recommendedServiceAmps = selectStandardOcpd(requiredAmps);

    // Voltage drop: single-phase 2*K*I*D/CM; three-phase sqrt(3)*K*I*D/CM.
    final phaseFactor = input.isThreePhase ? math.sqrt(3) : 2.0;
    final vdVolts = conductor.cmil > 0
        ? (phaseFactor *
                input.material.kFactor *
                requiredAmps *
                safeLength) /
            conductor.cmil
        : 0.0;
    final vdPercent = safeVoltage > 0 ? (vdVolts / safeVoltage) * 100.0 : 0.0;

    return LoadCalcResult(
      generalLightingVa: generalLightingVa,
      smallApplianceAndLaundryVa: smallAndLaundryVa,
      lightingDemandVa: lightingDemandVa,
      connectedLoadVa: connectedLoadVa,
      totalDemandVa: totalDemandVa,
      totalDemandKva: totalDemandKva,
      requiredAmps: requiredAmps,
      recommendedServiceAmps: recommendedServiceAmps,
      conductorAwg: conductor.awg,
      conductorAmpacity: conductor.ampacity(
        isCopper: input.material == ConductorMaterial.copper,
        tempC: input.tempRating.degreesC,
      ),
      conduitTradeSize: conduitTradeSize,
      voltageDropVolts: vdVolts,
      voltageDropPercent: vdPercent,
      isVoltageDropPass: vdPercent <= 3.0,
    );
  }

  static NecConductorSpec selectConductor({
    required double requiredAmps,
    required ConductorMaterial material,
    required InsulationTemp tempRating,
  }) {
    final isCopper = material == ConductorMaterial.copper;
    for (final spec in NecTables.conductors) {
      final ampacity = spec.ampacity(
        isCopper: isCopper,
        tempC: tempRating.degreesC,
      );
      if (ampacity > 0 && ampacity >= requiredAmps) {
        return spec;
      }
    }
    return NecTables.conductors.last;
  }

  static int selectStandardOcpd(double requiredAmps) {
    for (final rating in NecTables.standardOcpdRatings) {
      if (rating >= requiredAmps) {
        return rating;
      }
    }
    return NecTables.standardOcpdRatings.last;
  }
}

class FeederCalcResult {
  final double designAmps;
  final int ocpdAmps;
  final String conductorAwg;
  final int conductorAmpacity;
  final String conduitTradeSize;
  final double voltageDropVolts;
  final double voltageDropPercent;
  final bool isVoltageDropPass;

  const FeederCalcResult({
    required this.designAmps,
    required this.ocpdAmps,
    required this.conductorAwg,
    required this.conductorAmpacity,
    required this.conduitTradeSize,
    required this.voltageDropVolts,
    required this.voltageDropPercent,
    required this.isVoltageDropPass,
  });
}

class FeederEngine {
  const FeederEngine._();

  static FeederCalcResult calculate({
    required double continuousAmps,
    required double nonContinuousAmps,
    required double voltage,
    required bool isThreePhase,
    required double oneWayLengthFt,
    required ConductorMaterial material,
    required InsulationTemp tempRating,
  }) {
    final safeCont = math.max(0.0, continuousAmps);
    final safeNonCont = math.max(0.0, nonContinuousAmps);
    final safeVoltage = voltage > 0 ? voltage : 208.0;
    final safeLength = math.max(0.0, oneWayLengthFt);

    // NEC 215.2(A)(1): 125% of continuous + 100% of noncontinuous.
    final designAmps = (safeCont * 1.25) + safeNonCont;
    final actualLoadAmps = safeCont + safeNonCont;

    final conductor = LoadCalcEngine.selectConductor(
      requiredAmps: designAmps,
      material: material,
      tempRating: tempRating,
    );
    final ocpd = LoadCalcEngine.selectStandardOcpd(designAmps);
    final phaseFactor = isThreePhase ? math.sqrt(3) : 2.0;
    final vdVolts = conductor.cmil > 0
        ? (phaseFactor *
                material.kFactor *
                actualLoadAmps *
                safeLength) /
            conductor.cmil
        : 0.0;
    final vdPercent = safeVoltage > 0 ? (vdVolts / safeVoltage) * 100.0 : 0.0;

    return FeederCalcResult(
      designAmps: designAmps,
      ocpdAmps: ocpd,
      conductorAwg: conductor.awg,
      conductorAmpacity: conductor.ampacity(
        isCopper: material == ConductorMaterial.copper,
        tempC: tempRating.degreesC,
      ),
      conduitTradeSize: isThreePhase ? conductor.emt4Cond : conductor.emt3Cond,
      voltageDropVolts: vdVolts,
      voltageDropPercent: vdPercent,
      isVoltageDropPass: vdPercent <= 3.0,
    );
  }
}

class OcpdCalcResult {
  final double requiredOcpdAmps;
  final int standardOcpdAmps;
  final bool isAicCompliant;
  final double min10FtTapAmpacity;
  final double min25FtTapAmpacity;

  const OcpdCalcResult({
    required this.requiredOcpdAmps,
    required this.standardOcpdAmps,
    required this.isAicCompliant,
    required this.min10FtTapAmpacity,
    required this.min25FtTapAmpacity,
  });
}

class OcpdEngine {
  const OcpdEngine._();

  static OcpdCalcResult evaluate({
    required double loadAmps,
    required bool isContinuous,
    required double availableFaultKaic,
    required double deviceAicKaic,
    required double feederOcpdAmps,
  }) {
    final safeLoad = math.max(0.0, loadAmps);
    final requiredOcpd = isContinuous ? safeLoad * 1.25 : safeLoad;
    final standardOcpd = LoadCalcEngine.selectStandardOcpd(requiredOcpd);
    final isAicCompliant = deviceAicKaic >= availableFaultKaic;

    // NEC 240.21(B)(1) 10-ft tap >= 10% of feeder OCPD; (B)(2) 25-ft tap >= 1/3 feeder OCPD.
    final safeFeederOcpd = math.max(0.0, feederOcpdAmps);
    final min10FtTap = math.max(safeLoad, safeFeederOcpd * 0.10);
    final min25FtTap = math.max(safeLoad, safeFeederOcpd / 3.0);

    return OcpdCalcResult(
      requiredOcpdAmps: requiredOcpd,
      standardOcpdAmps: standardOcpd,
      isAicCompliant: isAicCompliant,
      min10FtTapAmpacity: min10FtTap,
      min25FtTapAmpacity: min25FtTap,
    );
  }
}

class GroundingEngine {
  const GroundingEngine._();

  static NecGecEntry lookupGec(int serviceTableIndex) {
    final idx = serviceTableIndex.clamp(0, NecTables.gecTable.length - 1);
    return NecTables.gecTable[idx];
  }

  static NecEgcEntry lookupEgc(int ocpdAmps) {
    for (final entry in NecTables.egcTable) {
      if (ocpdAmps <= entry.maxOcpdAmps) {
        return entry;
      }
    }
    return NecTables.egcTable.last;
  }

  static bool isSingleRodCompliant(double measuredOhms) => measuredOhms <= 25.0;
}
