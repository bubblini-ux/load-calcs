import 'package:flutter_test/flutter_test.dart';
import 'package:nec_ci_workflow/features/release_1_load_calc/load_calc_engine.dart';

void main() {
  group('LoadCalcEngine (NEC 220 & 310.16)', () {
    test('calculates residential 240V 1-phase demand load and service size', () {
      const input = LoadCalcInput(
        floorAreaSqFt: 2400,
        smallAppCircuits: 2,
        laundryCircuits: 1,
        nonContinuousVa: 12000,
        continuousVa: 4800,
        voltage: 240,
        isThreePhase: false,
        oneWayLengthFt: 85,
        material: ConductorMaterial.copper,
        tempRating: InsulationTemp.c75,
        applyContinuousFactor: true,
      );

      final result = LoadCalcEngine.calculate(input);

      // General lighting: 2400*3 = 7200; SA+L: 3*1500 = 4500 => subtotal = 11700 VA
      // NEC Table 220.42: 3000 + (8700 * 0.35) = 6045 VA
      // Total demand: 6045 + 12000 + (4800 * 1.25) = 24045 VA (24.045 kVA)
      // Current: 24045 / 240 = 100.1875 A -> 110A standard OCPD, 2 AWG Cu (115A @ 75C)
      expect(result.generalLightingVa, closeTo(7200, 0.01));
      expect(result.smallApplianceAndLaundryVa, closeTo(4500, 0.01));
      expect(result.lightingDemandVa, closeTo(6045, 0.01));
      expect(result.totalDemandVa, closeTo(24045, 0.01));
      expect(result.totalDemandKva, closeTo(24.045, 0.001));
      expect(result.requiredAmps, closeTo(100.1875, 0.01));
      expect(result.recommendedServiceAmps, equals(110));
      expect(result.conductorAwg, equals('2 AWG'));
      expect(result.isVoltageDropPass, isTrue);
    });

    test('flags voltage drop warning when run length exceeds 3%', () {
      const input = LoadCalcInput(
        floorAreaSqFt: 2400,
        smallAppCircuits: 2,
        laundryCircuits: 1,
        nonContinuousVa: 12000,
        continuousVa: 4800,
        voltage: 240,
        isThreePhase: false,
        oneWayLengthFt: 250,
        material: ConductorMaterial.copper,
        tempRating: InsulationTemp.c75,
      );

      final result = LoadCalcEngine.calculate(input);

      expect(result.voltageDropPercent, greaterThan(3.0));
      expect(result.isVoltageDropPass, isFalse);
    });
  });

  group('FeederEngine, OcpdEngine & GroundingEngine', () {
    test('sizes commercial 3-phase feeder and conduit', () {
      final result = FeederEngine.calculate(
        continuousAmps: 96,
        nonContinuousAmps: 45,
        voltage: 208,
        isThreePhase: true,
        oneWayLengthFt: 100,
        material: ConductorMaterial.copper,
        tempRating: InsulationTemp.c75,
      );

      // 96*1.25 + 45 = 165 A -> 2/0 AWG Cu (175A @ 75C), 175A OCPD
      expect(result.designAmps, closeTo(165, 0.01));
      expect(result.conductorAwg, equals('2/0 AWG'));
      expect(result.ocpdAmps, equals(175));
      expect(result.conduitTradeSize, equals('2"'));
      expect(result.isVoltageDropPass, isTrue);
    });

    test('evaluates AIC compliance and 10-ft / 25-ft tap rules', () {
      final pass = OcpdEngine.evaluate(
        loadAmps: 90,
        isContinuous: true,
        availableFaultKaic: 42,
        deviceAicKaic: 65,
        feederOcpdAmps: 400,
      );
      expect(pass.isAicCompliant, isTrue);
      expect(pass.standardOcpdAmps, equals(125)); // 90*1.25=112.5 -> 125A
      expect(pass.min10FtTapAmpacity, closeTo(90, 0.01));
      expect(pass.min25FtTapAmpacity, closeTo(133.33, 0.05));

      final fail = OcpdEngine.evaluate(
        loadAmps: 90,
        isContinuous: false,
        availableFaultKaic: 42,
        deviceAicKaic: 22,
        feederOcpdAmps: 400,
      );
      expect(fail.isAicCompliant, isFalse);
    });

    test('looks up Table 250.66 GEC, Table 250.122 EGC, and 25 ohm rule', () {
      final gec = GroundingEngine.lookupGec(2); // 2/0 or 3/0 Cu service
      final egc = GroundingEngine.lookupEgc(200);

      expect(gec.gecCopperAwg, equals('4 AWG'));
      expect(egc.egcCopperAwg, equals('6 AWG'));
      expect(GroundingEngine.isSingleRodCompliant(18.5), isTrue);
      expect(GroundingEngine.isSingleRodCompliant(32.0), isFalse);
    });
  });
}
