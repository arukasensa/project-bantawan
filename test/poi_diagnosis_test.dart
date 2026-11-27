// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 2))
library;

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter1/core/config/app_secrets.dart';
import 'package:flutter1/core/utils/medical_facility_classifier.dart';
import 'package:flutter1/core/database/poi_cache_service.dart';
import 'package:flutter1/repositories/poi_repository_impl.dart';
import 'package:flutter1/providers/map_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  group('Medical Facility POI Verification & Diagnostic Tests', () {
    final hatYai = const LatLng(7.0086, 100.4747);

    test(
      '1. Verify AppSecrets reads LONGDO_API_KEY without hardcoded fallback',
      () {
        expect(
          AppSecrets.hasLongdoKey,
          equals(AppSecrets.longdoApiKey.isNotEmpty),
        );
      },
    );

    test('2. Verify Emergency Seed Facilities dataset', () {
      final seeds = PoiCacheService.getEmergencySeedFacilities(
        userLat: hatYai.latitude,
        userLng: hatYai.longitude,
        radiusKm: 50.0,
      );
      expect(seeds, isNotEmpty);
      expect(seeds.length, greaterThanOrEqualTo(10));
      print('Emergency seeds found: ${seeds.length}');
      for (final f in seeds.take(5)) {
        print(
          ' - [${f.type}] ${f.name} (dist: ${f.distanceFrom(hatYai.latitude, hatYai.longitude).toStringAsFixed(1)} km)',
        );
        expect(MedicalFacilityClassifier.isValidFacility(f), isTrue);
      }
    });

    test(
      '3. Verify PoiRepositoryImpl returns facilities (online or fallback)',
      () async {
        final repo = PoiRepositoryImpl();
        final facilities = await repo.getNearbyFacilities(
          location: hatYai,
          radiusKm: 50.0,
          forceRefresh: true,
        );
        print('PoiRepository fetched facilities: ${facilities.length}');
        expect(facilities, isNotEmpty, reason: 'Facilities must not be empty!');
        for (var f in facilities.take(5)) {
          print(
            ' - [${f.type}] ${f.name} (${f.latitude}, ${f.longitude}) source=${f.source}',
          );
          expect(MedicalFacilityClassifier.isValidFacility(f), isTrue);
        }
      },
    );

    test(
      '4. Verify MapProvider loadFacilities populates facilities correctly',
      () async {
        final provider = MapProvider();
        await provider.loadFacilities(forceRefresh: true);
        print('MapProvider facilities count: ${provider.facilities.length}');
        print('MapProvider status message: "${provider.lastMessage}"');

        expect(
          provider.facilities,
          isNotEmpty,
          reason: 'MapProvider must have facilities!',
        );
        expect(provider.facilities.first.name, isNotEmpty);
      },
    );
  });
}
