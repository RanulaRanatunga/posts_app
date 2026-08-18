import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/config/app_config.dart';

void main() {
  group('AppConfig.resolve', () {
    test('resolve_withDevEnvironment_appliesDevDefaults', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'dev',
        fallback: Environment.production,
      );

      expect(config.environment, Environment.dev);
      expect(config.paginationLimit, 10);
      expect(config.searchDebounceMs, 300);
    });

    test('resolve_withStagingEnvironment_appliesStagingDefaults', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'staging',
        fallback: Environment.dev,
      );

      expect(config.environment, Environment.staging);
      expect(config.paginationLimit, 15);
      expect(config.searchDebounceMs, 500);
    });

    test('resolve_withProductionEnvironment_appliesProductionDefaults', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'production',
        fallback: Environment.dev,
      );

      expect(config.environment, Environment.production);
      expect(config.paginationLimit, 20);
      expect(config.searchDebounceMs, 800);
    });

    test('resolve_withUnrecognisedEnvironment_fallsBackToProvidedDefault', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'nonsense',
        fallback: Environment.staging,
      );

      expect(config.environment, Environment.staging);
      expect(config.paginationLimit, 15);
    });

    test('resolve_withEmptyEnvironment_fallsBackToProvidedDefault', () {
      final config = AppConfig.resolve(
        rawEnvironment: '',
        fallback: Environment.dev,
      );

      expect(config.environment, Environment.dev);
    });

    test('resolve_withExplicitOverrides_overridesDefaults', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'dev',
        fallback: Environment.dev,
        apiBaseUrl: 'https://staging.example.com',
        paginationLimit: 42,
        searchDebounceMs: 111,
      );

      expect(config.apiBaseUrl, 'https://staging.example.com');
      expect(config.paginationLimit, 42);
      expect(config.searchDebounceMs, 111);
    });

    test('resolve_withInvalidOverrides_ignoresThemAndKeepsDefaults', () {
      final config = AppConfig.resolve(
        rawEnvironment: 'dev',
        fallback: Environment.dev,
        apiBaseUrl: '',
        paginationLimit: 0,
        searchDebounceMs: -5,
      );

      expect(config.apiBaseUrl, 'https://dummyjson.com');
      expect(config.paginationLimit, 10);
      expect(config.searchDebounceMs, 300);
    });

    test('resolve_environmentAliases_mapToTheSameEnvironment', () {
      for (final alias in <String>['prod', 'PRODUCTION', ' Production ']) {
        expect(
          AppConfig.resolve(rawEnvironment: alias, fallback: Environment.dev)
              .environment,
          Environment.production,
          reason: 'alias "$alias" should resolve to production',
        );
      }
    });

    test('searchDebounce_convertsMillisecondsToDuration', () {
      const config = AppConfig.stagingDefaults;
      expect(config.searchDebounce, const Duration(milliseconds: 500));
    });

    test('showEnvironmentBanner_isHiddenOnlyInProduction', () {
      expect(Environment.dev.showEnvironmentBanner, isTrue);
      expect(Environment.staging.showEnvironmentBanner, isTrue);
      expect(Environment.production.showEnvironmentBanner, isFalse);
    });

    test('threeEnvironments_haveDistinctRuntimeBehaviour', () {
      final limits = <int>{
        AppConfig.devDefaults.paginationLimit,
        AppConfig.stagingDefaults.paginationLimit,
        AppConfig.productionDefaults.paginationLimit,
      };
      final debounces = <int>{
        AppConfig.devDefaults.searchDebounceMs,
        AppConfig.stagingDefaults.searchDebounceMs,
        AppConfig.productionDefaults.searchDebounceMs,
      };

      expect(limits.length, 3);
      expect(debounces.length, 3);
    });
  });
}
